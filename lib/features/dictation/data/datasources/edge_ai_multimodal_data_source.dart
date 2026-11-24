import "dart:async";
import "dart:io";
import "dart:typed_data";

import "package:flutter_edge_ai/flutter_edge_ai.dart";
import "package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/errors/app_error.dart";
import "edge_ai_llm_data_source.dart";
import "multimodal_data_source.dart";

/// Consigne système de transcription.
///
/// Un LLM multimodal tend à *répondre* à l'audio plutôt qu'à le transcrire :
/// la consigne le cantonne à restituer la parole, dans la langue voulue.
String buildTranscribeInstruction(String? language) {
  final target = switch (language) {
    "fr" => "French",
    "en" => "English",
    _ => "the spoken language",
  };
  return "You are a speech-to-text engine. Transcribe the audio verbatim in "
      "$target. Output only the transcription, with no comment and no "
      "translation.";
}

/// ASR + nettoyage par un seul modèle Gemma 4 (LiteRT-LM, audio activé).
///
/// Le modèle est chargé une seule fois (`supportAudio: true`) ; chaque appel
/// ouvre une session neuve, fermée dans un `finally`, pour que le KV cache ne
/// survive pas d'un texte à l'autre.
class EdgeAiMultimodalDataSource implements MultimodalDataSource {
  EdgeAiMultimodalDataSource();

  InferenceModel? _model;
  InferenceModelSession? _session;
  LlmInferenceParams _params = const LlmInferenceParams();
  bool _runtimeReady = false;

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

    try {
      await _ensureRuntime();
      await FlutterEdgeAi.installModel(
        modelType: litertlmModelType(modelPath),
        fileType: ModelFileType.litertlm,
      ).fromFile(modelPath).install();

      _model = await FlutterEdgeAi.getActiveModel(
        maxTokens: _params.maxTokens,
        preferredBackend: _params.backend,
        supportAudio: true,
      );
    } on Object catch (error) {
      await unload();
      throw LlmInferenceError(
        "Chargement du modèle multimodal impossible : $error",
      );
    }

    Log.i(
      "Modèle multimodal chargé (backend ${_params.backend.name})",
      tag: "llm",
    );
  }

  @override
  Stream<String> transcribe(Uint8List wav, {String? language}) async* {
    final model = _model;
    if (model == null) {
      throw const LlmInferenceError("Aucun modèle multimodal chargé");
    }

    await _closeSession();

    try {
      final session = await model.openSession(
        temperature: _params.temperature,
        topK: _params.topK,
        randomSeed: _params.randomSeed,
        maxOutputTokens: _params.maxOutputTokens,
        enableAudioModality: true,
        systemInstruction: buildTranscribeInstruction(language),
      );
      _session = session;

      await session.addQueryChunk(
        Message(text: "", isUser: true, audioBytes: wav),
      );
      yield* session.getResponseAsync();
    } on Object catch (error) {
      throw LlmInferenceError(error.toString());
    } finally {
      await _closeSession();
    }
  }

  @override
  Stream<String> run(String prompt) async* {
    final model = _model;
    if (model == null) {
      throw const LlmInferenceError("Aucun modèle multimodal chargé");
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

  @override
  Future<void> unload() async {
    await _closeSession();

    final model = _model;
    _model = null;
    if (model == null) return;

    try {
      await model.close();
    } on Object catch (error) {
      Log.w("Fermeture du modèle multimodal : $error", tag: "llm");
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
      Log.w("Fermeture de la session multimodale : $error", tag: "llm");
    }
  }
}
