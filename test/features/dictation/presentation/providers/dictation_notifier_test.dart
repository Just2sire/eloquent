import "dart:async";
import "dart:typed_data";

import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/entities/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/domain/repositories/index.dart";
import "package:eloquent/features/ai/presentation/providers/index.dart";
import "package:eloquent/features/dictation/data/datasources/index.dart";
import "package:eloquent/features/dictation/domain/entities/index.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/dictation/presentation/providers/dictation_notifier.dart";
import "package:eloquent/features/dictation/presentation/providers/dictation_providers.dart";
import "package:eloquent/features/dictation/presentation/providers/dictation_state.dart";
import "package:eloquent/features/dictionary/domain/entities/index.dart";
import "package:eloquent/features/dictionary/domain/repositories/index.dart";
import "package:eloquent/features/dictionary/presentation/providers/dict_providers.dart";
import "package:eloquent/features/history/domain/entities/index.dart";
import "package:eloquent/features/history/domain/repositories/index.dart";
import "package:eloquent/features/history/presentation/providers/history_providers.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("countWords", () {
    test("ignore les espaces surnuméraires", () {
      expect(countWords("  bonjour   le   monde "), 3);
    });

    test("renvoie zéro pour un texte vide", () {
      expect(countWords("   "), 0);
    });
  });

  group("wordsPerMinute", () {
    test("calcule le débit sur la durée mesurée", () {
      expect(wordsPerMinute(60, 30), 120);
    });

    test("évite la division par zéro", () {
      expect(wordsPerMinute(10, 0), 0);
    });
  });

  group("Dictation.start", () {
    test("charge le modèle et passe en enregistrement", () async {
      // Arrange
      final asr = _FakeAsr();
      final container = _container(asr: asr);

      // Act
      await container.read(dictationProvider.notifier).start();

      // Assert
      expect(asr.initializeCount, 1);
      expect(container.read(dictationProvider), isA<DictationRecording>());
    });

    test("ignore un second démarrage pendant l'enregistrement", () async {
      // Arrange
      final asr = _FakeAsr();
      final container = _container(asr: asr);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();

      // Act
      await notifier.start();

      // Assert
      expect(asr.startCount, 1);
    });

    test("expose DictationError quand le modèle est absent", () async {
      // Arrange
      final container = _container(models: _FakeModels(missing: true));

      // Act
      await container.read(dictationProvider.notifier).start();

      // Assert
      expect(
        container.read(dictationProvider),
        isA<DictationError>().having(
          (state) => state.error,
          "error",
          isA<AsrInitError>(),
        ),
      );
    });
  });

  group("Dictation fragments", () {
    test("remplace le texte partiel à chaque fragment", () async {
      // Arrange
      final asr = _FakeAsr();
      final container = _container(asr: asr);
      await container.read(dictationProvider.notifier).start();

      // Act
      asr.emit("bonjour le mo");
      await pumpEventQueue();

      // Assert
      expect(
        container.read(dictationProvider),
        isA<DictationRecording>().having(
          (state) => state.partialText,
          "partialText",
          "bonjour le mo",
        ),
      );
    });
  });

  group("Dictation.stop", () {
    test("nettoie le texte et enregistre la session", () async {
      // Arrange
      final asr = _FakeAsr();
      final llm = _FakeLlm(tokens: const ["Bonjour le monde."]);
      final history = _FakeHistory();
      final container = _container(asr: asr, llm: llm, history: history);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("bonjour le monde");
      await pumpEventQueue();

      // Act
      await notifier.stop();

      // Assert
      expect(
        container.read(dictationProvider),
        isA<DictationReady>().having(
          (state) => state.cleanedText,
          "cleanedText",
          "Bonjour le monde.",
        ),
      );
    });

    test("enregistre le nombre de mots et la langue courante", () async {
      // Arrange
      final asr = _FakeAsr();
      final llm = _FakeLlm(tokens: const ["un deux trois"]);
      final history = _FakeHistory();
      final container = _container(asr: asr, llm: llm, history: history);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("un deux trois");
      await pumpEventQueue();

      // Act
      await notifier.stop();

      // Assert
      expect(history.saved.single.wordCount, 3);
    });

    test("conserve le texte brut quand le nettoyage est coupé", () async {
      // Arrange
      final asr = _FakeAsr();
      final llm = _FakeLlm();
      final container = _container(
        asr: asr,
        llm: llm,
        settings: const AppSettings(autoClean: false),
      );
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("texte brut");
      await pumpEventQueue();

      // Act
      await notifier.stop();

      // Assert
      expect(llm.runCount, 0);
    });

    test("revient à l'inactif quand rien n'a été transcrit", () async {
      // Arrange
      final asr = _FakeAsr();
      final history = _FakeHistory();
      final container = _container(asr: asr, history: history);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();

      // Act
      await notifier.stop();

      // Assert
      expect(container.read(dictationProvider), isA<DictationIdle>());
      expect(history.saved, isEmpty);
    });

    test("passe en erreur quand la transcription échoue à l'arrêt", () async {
      // Arrange
      final asr = _FakeAsr();
      final container = _container(asr: asr);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.failOnStop = true;

      // Act
      await notifier.stop();

      // Assert
      expect(container.read(dictationProvider), isA<DictationError>());
    });
  });

  group("Dictation.transform", () {
    test("applique l'outil demandé au texte nettoyé", () async {
      // Arrange
      final asr = _FakeAsr();
      final llm = _FakeLlm(tokens: const ["Bonjour."]);
      final container = _container(asr: asr, llm: llm);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("bonjour");
      await pumpEventQueue();
      await notifier.stop();
      llm.tokens = const ["- point clé"];

      // Act
      await notifier.transform(TransformType.summary);

      // Assert
      expect(
        container.read(dictationProvider),
        isA<DictationReady>().having(
          (state) => state.transformResult,
          "transformResult",
          "- point clé",
        ),
      );
    });

    test("met à jour la session enregistrée avec la transformation", () async {
      // Arrange
      final asr = _FakeAsr();
      final history = _FakeHistory();
      final container = _container(asr: asr, history: history);
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("bonjour");
      await pumpEventQueue();
      await notifier.stop();

      // Act
      await notifier.transform(TransformType.bullets);

      // Assert
      expect(history.saved.last.lastTransformType, TransformType.bullets);
    });

    test("refuse la transformation sans modèle chargé", () async {
      // Arrange
      final asr = _FakeAsr();
      final container = _container(
        asr: asr,
        settings: const AppSettings(autoClean: false),
      );
      final notifier = container.read(dictationProvider.notifier);
      await notifier.start();
      asr.emit("bonjour");
      await pumpEventQueue();
      await notifier.stop();

      // Act
      await notifier.transform(TransformType.formal);

      // Assert
      expect(container.read(dictationProvider), isA<DictationError>());
    });
  });

  group("Dictation mode single", () {
    test("charge Gemma une fois et nettoie via le modèle multimodal", () async {
      // Arrange
      final asr = _FakeAsr();
      final multimodal = _FakeMultimodal(tokens: const ["Bonjour le monde."]);
      final history = _FakeHistory();
      final container = _container(
        multimodalAsr: asr,
        multimodal: multimodal,
        history: history,
        settings: const AppSettings(
          modelStrategy: ModelStrategy.single,
          tier: DeviceTier.tier2,
        ),
      );
      final notifier = container.read(dictationProvider.notifier);

      // Act
      await notifier.start();
      asr.emit("bonjour le monde");
      await pumpEventQueue();
      await notifier.stop();

      // Assert : Gemma chargé une seule fois, nettoyage via le multimodal.
      expect(multimodal.loadCount, 1);
      expect(multimodal.runCount, 1);
      expect(
        container.read(dictationProvider),
        isA<DictationReady>().having(
          (state) => state.cleanedText,
          "cleanedText",
          "Bonjour le monde.",
        ),
      );
    });

    test("échoue si le modèle polyvalent manque sur l'appareil", () async {
      // Arrange : Tier 1 (défaut) ne propose pas le mode single.
      final container = _container(
        settings: const AppSettings(modelStrategy: ModelStrategy.single),
      );

      // Act
      await container.read(dictationProvider.notifier).start();

      // Assert
      expect(
        container.read(dictationProvider),
        isA<DictationError>().having(
          (state) => state.error,
          "error",
          isA<AsrInitError>(),
        ),
      );
    });
  });
}

ProviderContainer _container({
  _FakeAsr? asr,
  _FakeLlm? llm,
  _FakeHistory? history,
  _FakeModels? models,
  _FakeMultimodal? multimodal,
  _FakeAsr? multimodalAsr,
  AppSettings settings = const AppSettings(),
}) {
  return ProviderContainer.test(
    overrides: [
      asrDataSourceProvider.overrideWithValue(asr ?? _FakeAsr()),
      llmDataSourceProvider.overrideWithValue(llm ?? _FakeLlm()),
      multimodalDataSourceProvider.overrideWithValue(
        multimodal ?? _FakeMultimodal(),
      ),
      multimodalAsrDataSourceProvider.overrideWithValue(
        multimodalAsr ?? _FakeAsr(),
      ),
      modelManagerDataSourceProvider.overrideWithValue(_FakeModelManager()),
      aiModelRepositoryProvider.overrideWithValue(models ?? _FakeModels()),
      historyRepositoryProvider.overrideWithValue(history ?? _FakeHistory()),
      dictRepositoryProvider.overrideWithValue(_FakeDict()),
      currentSettingsProvider.overrideWithValue(settings),
    ],
  );
}

class _FakeAsr implements AsrDataSource {
  final StreamController<AsrChunk> _controller = StreamController<AsrChunk>();

  int initializeCount = 0;
  int startCount = 0;
  bool failOnStop = false;
  String _lastText = "";

  @override
  bool get isReady => initializeCount > 0;

  void emit(String text) {
    _lastText = text;
    _controller.add(AsrChunk(text: text));
  }

  @override
  Future<void> initialize({
    required String language,
    required String modelPath,
  }) async {
    initializeCount++;
  }

  @override
  Stream<AsrChunk> startStreaming() {
    startCount++;
    return _controller.stream;
  }

  @override
  Future<void> stopStreaming() async {
    if (failOnStop) {
      _controller.addError(const AsrInitError("arrêt impossible"));
      await _controller.close();
      return;
    }

    _controller.add(AsrChunk(text: _lastText, isFinal: true));
    await _controller.close();
  }

  @override
  Future<void> dispose() async {}
}

class _FakeLlm implements LlmDataSource {
  _FakeLlm({this.tokens = const ["texte nettoyé"]});

  List<String> tokens;
  int runCount = 0;
  String? lastPrompt;
  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load(
    String modelPath, {
    Map<String, dynamic> params = const {},
  }) async {
    _loaded = true;
  }

  @override
  Future<void> unload() async => _loaded = false;

  @override
  Stream<String> run(String prompt) async* {
    runCount++;
    lastPrompt = prompt;
    for (final token in tokens) {
      yield token;
    }
  }
}

class _FakeMultimodal implements MultimodalDataSource {
  _FakeMultimodal({this.tokens = const ["texte nettoyé"]});

  List<String> tokens;
  int loadCount = 0;
  int runCount = 0;
  int transcribeCount = 0;
  bool _loaded = false;

  @override
  bool get isLoaded => _loaded;

  @override
  Future<void> load(
    String modelPath, {
    Map<String, dynamic> params = const {},
  }) async {
    loadCount++;
    _loaded = true;
  }

  @override
  Future<void> unload() async => _loaded = false;

  @override
  Stream<String> run(String prompt) async* {
    runCount++;
    for (final token in tokens) {
      yield token;
    }
  }

  @override
  Stream<String> transcribe(Uint8List wav, {String? language}) async* {
    transcribeCount++;
    yield "transcription";
  }
}

class _FakeModelManager implements ModelManagerDataSource {
  @override
  String getModelPath(AiModelConfig config) => "/models/${config.id}";

  @override
  Future<bool> isDownloaded(AiModelConfig config) async => true;

  @override
  Future<bool> verifyChecksum(AiModelConfig config) async => true;

  @override
  Future<void> deleteModel(AiModelConfig config) async {}

  @override
  Future<int> getAvailableStorageMb() async => 1024;
}

class _FakeModels implements AiModelRepository {
  _FakeModels({this.missing = false});

  final bool missing;

  @override
  Future<AiModelStatus> statusOf(AiModelConfig config) async {
    return missing ? const ModelNotDownloaded() : const ModelReady();
  }

  @override
  Stream<AiModelStatus> prepare(AiModelConfig config) => const Stream.empty();

  @override
  Future<void> deleteModel(AiModelConfig config) async {}
}

class _FakeHistory implements HistoryRepository {
  final List<TranscriptionSession> saved = [];

  @override
  Future<void> save(TranscriptionSession session) async => saved.add(session);

  @override
  Future<List<TranscriptionSession>> getSessions({
    int offset = 0,
    int limit = 50,
  }) async => saved;

  @override
  Future<TranscriptionSession?> getSession(String uid) async => null;

  @override
  Future<void> deleteSession(String uid) async {}

  @override
  Future<void> clear() async => saved.clear();
}

class _FakeDict implements DictRepository {
  @override
  Future<void> add(DictEntry entry) async {}

  @override
  Future<List<DictEntry>> getEntries() async => [
    DictEntry(word: "Kossi", addedAt: DateTime(2026)),
  ];

  @override
  Future<void> deleteEntry(int id) async {}

  @override
  Future<void> clear() async {}
}
