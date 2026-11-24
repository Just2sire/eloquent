import "dart:async";

import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:uuid/uuid.dart";

import "../../../../core/configs/logger.dart";
import "../../../../core/errors/app_error.dart";
import "../../../ai/domain/entities/index.dart";
import "../../../ai/domain/enums/index.dart";
import "../../../ai/presentation/providers/index.dart";
import "../../../dictionary/presentation/providers/dict_providers.dart";
import "../../../history/domain/entities/index.dart";
import "../../../history/presentation/providers/history_providers.dart";
import "../../../settings/domain/entities/index.dart";
import "../../../settings/presentation/providers/settings_providers.dart";
import "../../data/datasources/index.dart";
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

  @override
  DictationState build() {
    ref.onDispose(() {
      unawaited(_chunks?.cancel());
      _chunks = null;
    });

    return const DictationIdle();
  }

  /// Charge les modèles si nécessaire, puis ouvre la capture micro.
  Future<void> start() async {
    final current = state;
    if (current is DictationRecording ||
        current is DictationPreparing ||
        current is DictationCleaning) {
      return;
    }

    state = const DictationPreparing();
    try {
      final settings = ref.read(currentSettingsProvider);
      final String asrPath;
      if (_isSingle(settings)) {
        // Un seul modèle (Gemma) sert l'ASR et le nettoyage : on le charge une
        // fois, et `_llmPath` pointe le même bundle.
        asrPath = await _prepareSingle(settings);
        _llmPath = asrPath;
      } else {
        asrPath = await _prepareAsr(settings);
        _llmPath = await _prepareLlm(settings);
      }

      final stream = _asr(settings).startStreaming();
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
      await _asr(ref.read(currentSettingsProvider)).stopStreaming();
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

    final settings = ref.read(currentSettingsProvider);
    if (_llmPath == null || !_cleanerLoaded(settings)) {
      state = const DictationError(
        error: LlmInferenceError("Nettoyage indisponible : modèle non chargé"),
      );
      return;
    }

    state = current.copyWith(isTransforming: true);
    final buffer = StringBuffer();

    try {
      final prompt = buildTransformPrompt(
        text: current.cleanedText,
        type: type,
        language: settings.asrLanguage,
      );
      await for (final token in _cleanerRun(settings, prompt)) {
        buffer.write(token);
      }
    } on AppError catch (error) {
      state = DictationError(error: error);
      return;
    }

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

  bool _isSingle(AppSettings settings) =>
      settings.modelStrategy == ModelStrategy.single;

  /// Source ASR active selon la stratégie : Gemma multimodal ou Sherpa.
  AsrDataSource _asr(AppSettings settings) => _isSingle(settings)
      ? ref.read(multimodalAsrDataSourceProvider)
      : ref.read(asrDataSourceProvider);

  /// Flux de nettoyage selon la stratégie : Gemma multimodal ou Qwen.
  Stream<String> _cleanerRun(AppSettings settings, String prompt) =>
      _isSingle(settings)
      ? ref.read(multimodalDataSourceProvider).run(prompt)
      : ref.read(llmDataSourceProvider).run(prompt);

  bool _cleanerLoaded(AppSettings settings) => _isSingle(settings)
      ? ref.read(multimodalDataSourceProvider).isLoaded
      : ref.read(llmDataSourceProvider).isLoaded;

  /// Charge Gemma une fois (ASR + nettoyage) et initialise l'ASR multimodal.
  Future<String> _prepareSingle(AppSettings settings) async {
    final config = ref.read(singleStrategyModelProvider(settings.tier));
    if (config == null) {
      throw const AsrInitError(
        "Modèle multimodal indisponible sur cet appareil",
      );
    }

    await _ensureDownloaded(
      config,
      const AsrInitError("Modèle multimodal non téléchargé"),
    );

    final path = ref.read(modelManagerDataSourceProvider).getModelPath(config);
    final multimodal = ref.read(multimodalDataSourceProvider);
    if (!multimodal.isLoaded || _llmPath != path) {
      await multimodal.load(path, params: config.params);
    }

    final asr = ref.read(multimodalAsrDataSourceProvider);
    final key = "${settings.asrLanguage.name}|$path";
    if (!asr.isReady || _asrKey != key) {
      await asr.initialize(
        language: settings.asrLanguage.name,
        modelPath: path,
      );
      _asrKey = key;
    }

    return path;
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

  /// Charge le modèle de nettoyage ; renvoie son chemin, ou `null` si le
  /// nettoyage n'est pas disponible. Une dictée doit rester possible sans lui.
  Future<String?> _prepareLlm(AppSettings settings) async {
    if (!settings.autoClean) return null;

    final config = ref.read(llmModelProvider(settings.tier));
    if (config == null) return null;

    final status = await ref.read(aiModelRepositoryProvider).statusOf(config);
    if (status is ModelNotDownloaded) {
      Log.w(
        "Modèle de nettoyage absent : dictée sans nettoyage",
        tag: "dictation",
      );
      return null;
    }

    final path = ref.read(modelManagerDataSourceProvider).getModelPath(config);
    final llm = ref.read(llmDataSourceProvider);
    if (llm.isLoaded && _llmPath == path) return path;

    try {
      await llm.load(path, params: config.params);
      return path;
    } on AppError catch (error) {
      Log.w("Nettoyage indisponible : ${error.message}", tag: "dictation");
      return null;
    }
  }

  Future<void> _ensureDownloaded(AiModelConfig config, AppError missing) async {
    final status = await ref.read(aiModelRepositoryProvider).statusOf(config);
    if (status is ModelNotDownloaded) throw missing;
  }

  Future<String> _clean(String raw) async {
    if (_llmPath == null) return raw;

    final settings = ref.read(currentSettingsProvider);
    final buffer = StringBuffer();

    try {
      final prompt = buildCleanPrompt(
        rawText: raw,
        language: settings.asrLanguage,
        customWords: await _customWords(),
      );
      await for (final token in _cleanerRun(settings, prompt)) {
        buffer.write(token);
        state = DictationCleaning(
          rawText: raw,
          partialClean: buffer.toString(),
        );
      }
    } on AppError catch (error) {
      Log.w("Nettoyage interrompu : ${error.message}", tag: "dictation");
      return raw;
    }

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
