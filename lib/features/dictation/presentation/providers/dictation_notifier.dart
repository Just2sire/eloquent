import "dart:async";

import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:uuid/uuid.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/errors/app_error.dart";
import "../../../ai/domain/entities/index.dart";
import "../../../ai/presentation/providers/index.dart";
import "../../../dictionary/presentation/providers/dict_providers.dart";
import "../../../history/domain/entities/index.dart";
import "../../../history/presentation/providers/history_providers.dart";
import "../../../settings/domain/entities/index.dart";
import "../../../settings/presentation/providers/settings_providers.dart";
import "../../data/services/prompts.dart";
import "../../domain/entities/index.dart";
import "../../domain/enums/index.dart";
import "dictation_providers.dart";
import "dictation_state.dart";

part "dictation_notifier.g.dart";

/// Nombre de mots d'un texte, en ignorant les espaces surnuméraires.
int countWords(String text) {
  return text.split(RegExp(r"\s+")).where((word) => word.isNotEmpty).length;
}

/// Débit de dictée en mots par minute.
double wordsPerMinute(int wordCount, int durationSeconds) {
  if (durationSeconds <= 0) return 0;
  return wordCount * 60 / durationSeconds;
}

/// Orchestre le pipeline de dictée : capture, transcription, nettoyage,
/// sauvegarde, puis transformation à la demande.
@Riverpod(keepAlive: true)
class Dictation extends _$Dictation {
  static const _uuid = Uuid();

  StreamSubscription<AsrChunk>? _chunks;
  Completer<void>? _drained;
  final Stopwatch _stopwatch = Stopwatch();

  String _rawText = "";
  String? _asrKey;
  String? _llmPath;
  Future<void>? _preloading;
  Future<String?>? _llmLoading;
  Timer? _unloadTimer;

  @override
  DictationState build() {
    ref.onDispose(() {
      unawaited(_chunks?.cancel());
      _chunks = null;
      _cancelUnload();
    });

    // Un changement de langue, de palier ou de nettoyage rend les modèles
    // préchargés obsolètes : on les recharge avant le prochain appui.
    ref.listen(currentSettingsProvider, (previous, next) {
      if (previous == null) return;

      final stale =
          previous.asrLanguage != next.asrLanguage ||
          previous.tier != next.tier ||
          previous.autoClean != next.autoClean;
      if (stale) unawaited(preload());
    });

    return const DictationIdle();
  }

  /// Prépare les modèles avant le premier appui sur le micro.
  ///
  /// Le moteur ASR est chargé en entier ; le nettoyage LLM démarre en tâche de
  /// fond pour ne jamais retarder l'enregistrement. Un échec reste silencieux :
  /// `start()` le signalera à l'utilisateur.
  Future<void> preload() async {
    if (_isBusy) return;

    final pending = _preloading;
    if (pending != null) return pending;

    final loading = _preload();
    _preloading = loading;
    try {
      await loading;
    } finally {
      _preloading = null;
    }
  }

  /// Charge les modèles si nécessaire, puis ouvre la capture micro.
  Future<void> start() async {
    if (_isBusy) return;

    _cancelUnload();
    state = const DictationPreparing();
    try {
      final settings = ref.read(currentSettingsProvider);
      // Un préchargement en cours doit finir avant de recharger le moteur.
      await _preloading;
      final asrPath = await _prepareAsr(settings);
      // Le nettoyage se charge en tâche de fond : le micro ne l'attend pas.
      unawaited(_ensureLlm(settings));

      final stream = ref.read(asrDataSourceProvider).startStreaming();
      final drained = Completer<void>();
      _drained = drained;
      _rawText = "";
      _chunks = stream.listen(
        _onChunk,
        onError: _onChunkError,
        onDone: () {
          if (!drained.isCompleted) drained.complete();
        },
      );

      _stopwatch
        ..reset()
        ..start();
      state = const DictationRecording(partialText: "");
      Log.d("Dictée démarrée ($asrPath)", tag: "dictation");
    } on AppError catch (error) {
      _fail(error);
    }
  }

  /// Arrête la capture, nettoie le texte et enregistre la session.
  Future<void> stop() async {
    if (state is! DictationRecording) return;

    _stopwatch.stop();
    final elapsedSeconds = _stopwatch.elapsed.inSeconds;
    // Une dictée de moins d'une seconde donnerait un débit nul.
    final durationSeconds = elapsedSeconds > 0 ? elapsedSeconds : 1;

    try {
      await ref.read(asrDataSourceProvider).stopStreaming();
      // Le dernier fragment arrive par le flux : on attend qu'il soit traité
      // avant de lire `_rawText`.
      await _drained?.future;
    } on AppError catch (error) {
      _fail(error);
      return;
    }

    if (state is! DictationRecording) return;

    final raw = _rawText.trim();
    if (raw.isEmpty) {
      state = const DictationIdle();
      return;
    }

    state = DictationCleaning(rawText: raw);
    final cleaned = await _clean(raw);
    state = await _saveSession(
      raw: raw,
      cleaned: cleaned,
      durationSeconds: durationSeconds,
    );
  }

  /// Applique un outil de transformation au texte nettoyé.
  Future<void> transform(TransformType type) async {
    final current = state;
    if (current is! DictationReady || current.isTransforming) return;

    final llm = ref.read(llmDataSourceProvider);
    if (_llmPath == null || !llm.isLoaded) {
      state = const DictationError(
        error: LlmInferenceError("Nettoyage indisponible : modèle non chargé"),
      );
      return;
    }

    state = current.copyWith(isTransforming: true);
    final settings = ref.read(currentSettingsProvider);
    final buffer = StringBuffer();

    try {
      final prompt = buildTransformPrompt(
        text: current.cleanedText,
        type: type,
        language: settings.asrLanguage,
      );
      await for (final token in llm.run(prompt)) {
        buffer.write(token);
      }
    } on AppError catch (error) {
      _scheduleUnload();
      state = DictationError(error: error);
      return;
    }

    _scheduleUnload();
    final ready = current.copyWith(
      isTransforming: false,
      transformResult: buffer.toString().trim(),
      transformType: type,
    );
    state = ready;
    await _persistTransform(ready);
  }

  /// Ramène l'écran à l'état inactif.
  void reset() {
    _rawText = "";
    _stopwatch.reset();
    state = const DictationIdle();
  }

  /// Interprète le texte nettoyé comme une commande vocale (tool calling).
  ///
  /// Le LLM peut déclencher des outils (presse-papiers…) et renvoie une
  /// réponse texte stockée dans `transformResult` de [DictationReady].
  Future<void> runCommand() async {
    final current = state;
    if (current is! DictationReady || current.isTransforming) return;

    final llm = ref.read(llmDataSourceProvider);
    if (_llmPath == null || !llm.isLoaded) {
      state = const DictationError(
        error: LlmInferenceError(
          "Modèle non chargé : impossible d'exécuter la commande",
        ),
      );
      return;
    }

    state = DictationRunningCommand(rawText: current.cleanedText);
    final buffer = StringBuffer();

    try {
      final tools = _buildTools(current.cleanedText);
      await for (final event in llm.chat(current.cleanedText, tools)) {
        switch (event) {
          case LlmTextToken(:final token):
            buffer.write(token);
            final running = state;
            if (running is DictationRunningCommand) {
              state = DictationRunningCommand(
                rawText: running.rawText,
                partialResponse: buffer.toString(),
              );
            }
          case LlmDone():
            break;
        }
      }
    } on AppError catch (error) {
      _scheduleUnload();
      state = DictationError(error: error);
      return;
    }

    _scheduleUnload();
    state = current.copyWith(
      isTransforming: false,
      transformResult: buffer.toString().trim(),
      transformType: TransformType.command,
    );
    Log.i("Commande exécutée (${buffer.length} car.)", tag: "dictation");
  }

  /// Outils disponibles pour le tool calling.
  List<LlmTool> _buildTools(String transcription) {
    return [
      LlmTool(
        name: "copy_to_clipboard",
        description: "Copies a text to the device clipboard",
        parameters: const {
          "type": "object",
          "properties": {
            "text": {
              "type": "string",
              "description":
                  "The text to copy. Defaults to the dictated transcription.",
            },
          },
          "required": ["text"],
        },
        handler: (args) async {
          final text = args["text"] as String? ?? transcription;
          await Clipboard.setData(ClipboardData(text: text));
          return "Text copied to clipboard.";
        },
      ),
    ];
  }

  void _onChunk(AsrChunk chunk) {
    _rawText = chunk.text;
    if (state is DictationRecording) {
      state = DictationRecording(partialText: chunk.text);
    }
  }

  void _onChunkError(Object error) => _fail(_asAppError(error));

  void _fail(AppError error) {
    _stopwatch.stop();
    _rawText = "";
    state = DictationError(error: error);
    Log.e("Dictée interrompue", tag: "dictation", error: error.message);
  }

  Future<String> _prepareAsr(AppSettings settings) async {
    final config = ref.read(
      asrModelProvider(settings.tier, settings.asrLanguage),
    );
    if (config == null) {
      throw const AsrInitError("Modèle de reconnaissance non téléchargé");
    }

    await _ensureDownloaded(
      config,
      const AsrInitError("Modèle de reconnaissance non téléchargé"),
    );

    final path = ref.read(modelManagerDataSourceProvider).getModelPath(config);
    final asr = ref.read(asrDataSourceProvider);
    final key = "${settings.asrLanguage.name}|$path";

    if (asr.isReady && _asrKey == key) return path;

    await asr.initialize(language: settings.asrLanguage.name, modelPath: path);
    _asrKey = key;

    return path;
  }

  /// Charge le moteur ASR puis lance le nettoyage en tâche de fond.
  Future<void> _preload() async {
    final settings = ref.read(currentSettingsProvider);
    try {
      await _prepareAsr(settings);
    } on AppError catch (error) {
      Log.w(
        "Préchauffage du moteur impossible : ${error.message}",
        tag: "dictation",
      );
      return;
    }

    unawaited(_ensureLlm(settings));
  }

  /// Vrai quand le moteur est déjà mobilisé par une dictée en cours.
  bool get _isBusy =>
      state is DictationRecording ||
      state is DictationPreparing ||
      state is DictationCleaning;

  /// Charge le modèle de nettoyage s'il ne l'est pas déjà ; renvoie son
  /// chemin, ou `null` si le nettoyage n'est pas disponible.
  ///
  /// Une dictée doit rester possible sans lui : tous les échecs sont avalés.
  Future<String?> _ensureLlm(AppSettings settings) async {
    if (!settings.autoClean) {
      _llmPath = null;
      return null;
    }

    final pending = _llmLoading;
    if (pending != null) return pending;

    final loading = _loadLlm(settings);
    _llmLoading = loading;
    try {
      return await loading;
    } finally {
      _llmLoading = null;
    }
  }

  /// Démarre le compte à rebours de déchargement LLM après inactivité.
  void _scheduleUnload() {
    _cancelUnload();
    final minutes =
        ref.read(currentSettingsProvider).inactivityUnloadMinutes;
    if (minutes <= 0) return;
    _unloadTimer = Timer(Duration(minutes: minutes), _doUnload);
  }

  void _cancelUnload() {
    _unloadTimer?.cancel();
    _unloadTimer = null;
  }

  void _doUnload() {
    _unloadTimer = null;
    _llmPath = null;
    _llmLoading = null;
    final llm = ref.read(llmDataSourceProvider);
    if (!llm.isLoaded) return;
    unawaited(llm.unload());
    Log.i("LLM déchargé après inactivité", tag: "dictation");
  }

  Future<String?> _loadLlm(AppSettings settings) async {
    _cancelUnload();
    final config = ref.read(llmModelProvider(settings.tier));
    if (config == null) return null;

    try {
      final status = await ref
          .read(aiModelRepositoryProvider)
          .statusOf(config);
      if (status is ModelNotDownloaded) {
        Log.w(
          "Modèle de nettoyage absent : dictée sans nettoyage",
          tag: "dictation",
        );
        return null;
      }

      final manager = ref.read(modelManagerDataSourceProvider);
      final path = manager.getModelPath(config);
      final llm = ref.read(llmDataSourceProvider);
      if (llm.isLoaded && _llmPath == path) return path;

      await llm.load(path, params: config.params);
      _llmPath = path;
      return path;
    } on AppError catch (error) {
      Log.w("Nettoyage indisponible : ${error.message}", tag: "dictation");
      _llmPath = null;
      return null;
    }
  }

  Future<void> _ensureDownloaded(AiModelConfig config, AppError missing) async {
    final status = await ref.read(aiModelRepositoryProvider).statusOf(config);
    if (status is ModelNotDownloaded) throw missing;
  }

  Future<String> _clean(String raw) async {
    final settings = ref.read(currentSettingsProvider);
    // Le préchargement lancé à l'ouverture a eu le temps d'aboutir ; s'il
    // tourne encore, on l'attend plutôt que de nettoyer sans modèle.
    final llmPath = await _ensureLlm(settings);
    if (llmPath == null) return raw;

    final buffer = StringBuffer();

    try {
      final prompt = buildCleanPrompt(
        rawText: raw,
        language: settings.asrLanguage,
        customWords: await _customWords(),
        profile: settings.dictationProfile,
      );
      await for (final token in ref.read(llmDataSourceProvider).run(prompt)) {
        buffer.write(token);
        state = DictationCleaning(
          rawText: raw,
          partialClean: buffer.toString(),
        );
      }
    } on AppError catch (error) {
      Log.w("Nettoyage interrompu : ${error.message}", tag: "dictation");
      _scheduleUnload();
      return raw;
    }

    _scheduleUnload();
    final cleaned = buffer.toString().trim();
    return cleaned.isEmpty ? raw : cleaned;
  }

  Future<List<String>> _customWords() async {
    try {
      final entries = await ref.read(dictRepositoryProvider).getEntries();
      return entries.map((entry) => entry.word).toList(growable: false);
    } on AppError catch (error) {
      Log.w("Dictionnaire illisible : ${error.message}", tag: "dictation");
      return const [];
    }
  }

  Future<DictationReady> _saveSession({
    required String raw,
    required String cleaned,
    required int durationSeconds,
  }) async {
    final settings = ref.read(currentSettingsProvider);
    final wordCount = countWords(cleaned);
    final session = TranscriptionSession(
      uid: _uuid.v4(),
      createdAt: DateTime.now(),
      language: settings.asrLanguage,
      rawText: raw,
      cleanedText: cleaned,
      wordCount: wordCount,
      durationSeconds: durationSeconds,
      wpm: wordsPerMinute(wordCount, durationSeconds),
    );

    await _persist(session);

    // Le titre est généré en arrière-plan : l'état DictationReady est affiché
    // immédiatement, et l'historique se rafraîchit une fois le titre prêt.
    unawaited(_generateTitle(session.uid, cleaned, settings.asrLanguage));

    return DictationReady(
      uid: session.uid,
      createdAt: session.createdAt,
      rawText: session.rawText,
      cleanedText: session.cleanedText,
      wordCount: session.wordCount,
      wpm: session.wpm,
      durationSeconds: session.durationSeconds,
    );
  }

  /// Génère un titre court via le LLM et met à jour la session sauvegardée.
  Future<void> _generateTitle(
    String uid,
    String cleanedText,
    DictationLanguage language,
  ) async {
    if (_llmPath == null) return;

    final llm = ref.read(llmDataSourceProvider);
    if (!llm.isLoaded) return;

    final buffer = StringBuffer();
    try {
      final prompt = buildTitlePrompt(
        cleanedText: cleanedText,
        language: language,
      );
      await for (final token in llm.run(prompt)) {
        buffer.write(token);
      }
    } on AppError catch (error) {
      Log.w(
        "Génération de titre impossible : ${error.message}",
        tag: "dictation",
      );
      _scheduleUnload();
      return;
    }

    _scheduleUnload();
    if (!ref.mounted) return;
    final title = buffer.toString().trim();
    if (title.isEmpty) return;

    if (!ref.mounted) return;
    final repository = ref.read(historyRepositoryProvider);
    final session = await repository.getSession(uid);
    if (session == null) return;

    if (!ref.mounted) return;
    await _persist(
      TranscriptionSession(
        uid: session.uid,
        createdAt: session.createdAt,
        language: session.language,
        rawText: session.rawText,
        cleanedText: session.cleanedText,
        wordCount: session.wordCount,
        durationSeconds: session.durationSeconds,
        wpm: session.wpm,
        title: title,
        tags: session.tags,
        lastTransformResult: session.lastTransformResult,
        lastTransformType: session.lastTransformType,
      ),
    );

    if (!ref.mounted) return;
    // Rafraîchit la liste d'historique pour afficher le nouveau titre.
    ref.invalidate(historyProvider);
  }

  Future<void> _persistTransform(DictationReady ready) {
    return _persist(
      TranscriptionSession(
        uid: ready.uid,
        createdAt: ready.createdAt,
        language: ref.read(currentSettingsProvider).asrLanguage,
        rawText: ready.rawText,
        cleanedText: ready.cleanedText,
        wordCount: ready.wordCount,
        durationSeconds: ready.durationSeconds,
        wpm: ready.wpm,
        lastTransformResult: ready.transformResult,
        lastTransformType: ready.transformType,
      ),
    );
  }

  /// Écrit la session dans l'historique ; un échec est signalé mais ne doit
  /// pas faire perdre le texte déjà affiché.
  Future<void> _persist(TranscriptionSession session) async {
    try {
      await ref.read(historyRepositoryProvider).save(session);
    } on AppError catch (error) {
      Log.e(
        "Enregistrement de la session impossible",
        tag: "dictation",
        error: error.message,
      );
    }
  }
}

AppError _asAppError(Object error) {
  return error is AppError ? error : AsrInitError(error.toString());
}
