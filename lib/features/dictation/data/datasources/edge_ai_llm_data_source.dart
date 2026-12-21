import "dart:async";
import "dart:io";

import "package:flutter_edge_ai/flutter_edge_ai.dart";
import "package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/errors/app_error.dart";
import "../../domain/entities/index.dart";
import "llm_data_source.dart";

/// Clé de `params` : taille du contexte chargé en mémoire.
const String kLlmMaxTokens = "maxTokens";

/// Clé de `params` : température d'échantillonnage.
const String kLlmTemperature = "temperature";

/// Clé de `params` : nombre maximal de tokens générés.
const String kLlmMaxOutputTokens = "maxOutputTokens";

/// Clé de `params` : `topK` d'échantillonnage.
const String kLlmTopK = "topK";

/// Clé de `params` : graine du générateur aléatoire.
const String kLlmRandomSeed = "randomSeed";

/// Clé de `params` : backend d'inférence (`gpu`, `cpu`, `npu`).
const String kLlmBackend = "backend";

const int kDefaultLlmMaxTokens = 1024;
const double kDefaultLlmTemperature = 0.2;
const int kDefaultLlmMaxOutputTokens = 512;

/// Paramètres d'inférence, lus depuis `AiModelConfig.params`.
class LlmInferenceParams {
  const LlmInferenceParams({
    this.maxTokens = kDefaultLlmMaxTokens,
    this.temperature = kDefaultLlmTemperature,
    this.maxOutputTokens = kDefaultLlmMaxOutputTokens,
    this.topK,
    this.randomSeed,
    this.backend = PreferredBackend.gpu,
  });

  /// Lit les paramètres connus, en ignorant les clés absentes ou mal typées.
  factory LlmInferenceParams.fromMap(Map<String, dynamic> params) {
    return LlmInferenceParams(
      maxTokens: _readInt(params, kLlmMaxTokens, kDefaultLlmMaxTokens),
      temperature: _readDouble(
        params,
        kLlmTemperature,
        kDefaultLlmTemperature,
      ),
      maxOutputTokens: _readInt(
        params,
        kLlmMaxOutputTokens,
        kDefaultLlmMaxOutputTokens,
      ),
      topK: _readNullableInt(params, kLlmTopK),
      randomSeed: _readNullableInt(params, kLlmRandomSeed),
      backend: _readBackend(params, kLlmBackend),
    );
  }

  final int maxTokens;
  final double temperature;
  final int maxOutputTokens;
  final int? topK;
  final int? randomSeed;
  final PreferredBackend backend;
}

int _readInt(Map<String, dynamic> params, String key, int fallback) {
  final value = params[key];
  return value is num ? value.toInt() : fallback;
}

int? _readNullableInt(Map<String, dynamic> params, String key) {
  final value = params[key];
  return value is num ? value.toInt() : null;
}

double _readDouble(Map<String, dynamic> params, String key, double fallback) {
  final value = params[key];
  return value is num ? value.toDouble() : fallback;
}

PreferredBackend _readBackend(Map<String, dynamic> params, String key) {
  return switch (params[key]) {
    "cpu" => PreferredBackend.cpu,
    "npu" => PreferredBackend.npu,
    _ => PreferredBackend.gpu,
  };
}

/// Nettoyage du texte par LiteRT-LM (GPU OpenCL), entièrement on-device.
///
/// Le runtime vit dans le processus natif : aucun isolate n'est nécessaire ici,
/// les appels rendent la main au fil Dart entre deux tokens. Le bundle est
/// installé « sur place » (aucune copie), puis chargé en mémoire par
/// `getActiveModel` ; une session est ouverte à chaque exécution pour que le
/// KV cache ne survive pas d'un texte à l'autre.
class EdgeAiLlmDataSource implements LlmDataSource {
  EdgeAiLlmDataSource();

  InferenceModel? _model;
  InferenceModelSession? _session;
  InferenceChat? _chat;
  LlmInferenceParams _params = const LlmInferenceParams();
  bool _runtimeReady = false;
  ModelType _loadedModelType = ModelType.general;

  @override
  bool get isLoaded => _model != null;

  @override
  Future<void> load(
    String modelPath, {
    Map<String, dynamic> params = const {},
  }) async {
    await unload();

    if (!File(modelPath).existsSync()) {
      throw LlmInferenceError("Bundle introuvable : $modelPath");
    }

    _params = LlmInferenceParams.fromMap(params);
    final modelType = litertlmModelType(modelPath);

    try {
      await _ensureRuntime();
      await FlutterEdgeAi.installModel(
        modelType: modelType,
        fileType: ModelFileType.litertlm,
      ).fromFile(modelPath).install();

      _model = await FlutterEdgeAi.getActiveModel(
        maxTokens: _params.maxTokens,
        preferredBackend: _params.backend,
      );
      _loadedModelType = modelType;
    } on Object catch (error) {
      await unload();
      throw LlmInferenceError("Chargement du LLM impossible : $error");
    }

    Log.i("LLM chargé (backend ${_params.backend.name})", tag: "llm");
  }

  @override
  Future<void> unload() async {
    await _closeSession();
    await _closeChat();

    final model = _model;
    _model = null;
    _loadedModelType = ModelType.general;
    if (model == null) return;

    try {
      await model.close();
    } on Object catch (error) {
      Log.w("Fermeture du LLM : $error", tag: "llm");
    }
  }

  /// Le prompt reçu porte l'ensemble des consignes : le contrat
  /// `LlmDataSource.run(prompt)` n'a qu'un seul tour d'entrée.
  @override
  Stream<String> run(String prompt) async* {
    final model = _model;
    if (model == null) {
      throw const LlmInferenceError("Aucun modèle LLM chargé");
    }

    await _closeSession();

    try {
      final session = await model.openSession(
        temperature: _params.temperature,
        topK: _params.topK,
        randomSeed: _params.randomSeed,
        maxOutputTokens: _params.maxOutputTokens,
      );
      _session = session;

      await session.addQueryChunk(Message(text: prompt, isUser: true));
      yield* session.getResponseAsync();
    } on Object catch (error) {
      throw LlmInferenceError(error.toString());
    } finally {
      await _closeSession();
    }
  }

  /// Exécute un tour d'inférence avec appels d'outils via `InferenceChat`.
  ///
  /// Crée un chat éphémère (fermé après chaque appel), transmet [userMessage]
  /// au modèle avec les déclarations [tools] puis émet des [LlmTextToken] au
  /// fil de la génération. Les outils détectés sont exécutés en coulisse par
  /// `generateChatResponseWithTools` ; leur résultat est renvoyé au modèle
  /// avant la réponse finale. Le flux se termine par [LlmDone].
  @override
  Stream<LlmEvent> chat(String userMessage, List<LlmTool> tools) async* {
    final model = _model;
    if (model == null) {
      throw const LlmInferenceError("Aucun modèle LLM chargé");
    }

    await _closeChat();
    await _closeSession();

    final edgeTools =
        tools
            .map(
              (t) => Tool(
                name: t.name,
                description: t.description,
                parameters: t.parameters,
              ),
            )
            .toList();

    try {
      final inferenceChat = await model.openChat(
        temperature: _params.temperature,
        topK: _params.topK,
        randomSeed: _params.randomSeed,
        maxOutputTokens: _params.maxOutputTokens,
        tools: edgeTools,
        supportsFunctionCalls: true,
        modelType: _loadedModelType,
      );
      _chat = inferenceChat;

      await inferenceChat.addQuery(Message(text: userMessage, isUser: true));

      final buffer = StringBuffer();

      await for (final response in inferenceChat.generateChatResponseWithTools(
        onToolCall: (call) async {
          final tool = tools.firstWhere(
            (t) => t.name == call.name,
            orElse:
                () =>
                    throw LlmInferenceError("Outil inconnu : ${call.name}"),
          );
          final result = await tool.handler(call.args);
          return {"result": result};
        },
      )) {
        if (response is TextResponse) {
          buffer.write(response.token);
          yield LlmTextToken(response.token);
        }
      }

      yield LlmDone(buffer.toString().trim());
    } on AppError {
      rethrow;
    } on Object catch (error) {
      throw LlmInferenceError("Inférence avec outils échouée : $error");
    } finally {
      await _closeChat();
    }
  }

  Future<void> _ensureRuntime() async {
    if (_runtimeReady) return;

    await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);
    _runtimeReady = true;
  }

  Future<void> _closeSession() async {
    final session = _session;
    _session = null;
    if (session == null) return;

    try {
      await session.close();
    } on Object catch (error) {
      Log.w("Fermeture de la session LLM : $error", tag: "llm");
    }
  }

  Future<void> _closeChat() async {
    final chat = _chat;
    _chat = null;
    if (chat == null) return;

    try {
      await chat.close();
    } on Object catch (error) {
      Log.w("Fermeture du chat LLM : $error", tag: "llm");
    }
  }
}

/// Famille du bundle, déduite du nom de fichier.
///
/// `flutter_edge_ai` en tire le gabarit de conversation et les paramètres
/// d'échantillonnage : étiqueter Qwen3 comme un modèle générique activerait le
/// mauvais gabarit, et notamment le mode « réflexion » par défaut.
ModelType litertlmModelType(String path) {
  final name = path.split(RegExp(r"[/\\]")).last.toLowerCase();

  if (name.contains("qwen3.5") || name.contains("qwen3_5")) {
    return ModelType.qwen35;
  }
  if (name.contains("qwen3.6") || name.contains("qwen3_6")) {
    return ModelType.qwen35;
  }
  if (name.contains("qwen3")) return ModelType.qwen3;
  if (name.contains("qwen2")) return ModelType.qwen;
  if (name.contains("gemma4") || name.contains("gemma-4")) {
    return ModelType.gemma4;
  }
  if (name.contains("gemma3") || name.contains("gemma-3")) {
    return ModelType.gemmaIt;
  }
  if (name.contains("functiongemma")) return ModelType.functionGemma;
  if (name.contains("deepseek")) return ModelType.deepSeek;
  if (name.contains("phi")) return ModelType.phi;
  if (name.contains("llama")) return ModelType.llama;

  return ModelType.general;
}
