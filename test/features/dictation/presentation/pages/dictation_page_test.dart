import "package:eloquent/core/errors/app_error.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/dictation/presentation/pages/dictation_page.dart";
import "package:eloquent/features/dictation/presentation/providers/index.dart";
import "package:eloquent/features/dictation/presentation/widgets/index.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("l'ouverture de l'écran précharge le moteur", (tester) async {
    // Arrange
    final notifier = _StubDictation(const DictationIdle());

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(notifier.preloadCount, 1);
  });

  testWidgets("l'état inactif propose de démarrer la dictée", (tester) async {
    // Arrange
    final notifier = _StubDictation(const DictationIdle());
    await _pumpPage(tester, notifier);

    // Act
    await tester.tap(find.byIcon(Icons.mic_rounded));

    // Assert
    expect(notifier.startCount, 1);
  });

  testWidgets("la préparation affiche le chargement du moteur", (tester) async {
    // Arrange
    final notifier = _StubDictation(const DictationPreparing());

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(find.text("Préparation du moteur local…"), findsOneWidget);
  });

  testWidgets("l'enregistrement affiche l'hypothèse et arrête la capture", (
    tester,
  ) async {
    // Arrange
    final notifier = _StubDictation(
      const DictationRecording(partialText: "bonjour le monde"),
    );
    await _pumpPage(tester, notifier);

    // Act
    await tester.tap(find.byIcon(Icons.stop_rounded));

    // Assert
    expect(notifier.stopCount, 1);

    // Démonte pour annuler le chrono (Timer.periodic) de la vue.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("l'enregistrement affiche le texte partiel et la waveform", (
    tester,
  ) async {
    // Arrange
    final notifier = _StubDictation(
      const DictationRecording(partialText: "bonjour le monde"),
    );

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(find.text("bonjour le monde"), findsOneWidget);
    expect(find.byType(DictationWaveform), findsOneWidget);

    // La vue démarre un chrono et une animation infinis : on démonte pour
    // annuler le Timer avant la fin du test.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("le résultat expose le texte nettoyé et les statistiques", (
    tester,
  ) async {
    // Arrange
    final notifier = _StubDictation(_readyState());

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(find.text("Bonjour le monde."), findsOneWidget);
    expect(find.text("3 mots"), findsOneWidget);
  });

  testWidgets("une puce de transformation applique l'outil demandé", (
    tester,
  ) async {
    // Arrange
    final notifier = _StubDictation(_readyState());
    await _pumpPage(tester, notifier);

    // Act
    await tester.tap(find.widgetWithText(ChoiceChip, "Points clés"));
    await tester.pump();

    // Assert
    expect(notifier.lastTransform, TransformType.summary);
  });

  testWidgets("l'erreur micro affiche un message actionnable", (tester) async {
    // Arrange
    final notifier = _StubDictation(
      const DictationError(error: MicrophonePermissionError()),
    );

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(
      find.text(
        "Micro inaccessible. Autorise le microphone dans les réglages "
        "Android, puis réessaie.",
      ),
      findsOneWidget,
    );
  });

  testWidgets("le résultat propose de voir les modifications", (tester) async {
    // Arrange
    final notifier = _StubDictation(_readyState());

    // Act
    await _pumpPage(tester, notifier);

    // Assert
    expect(find.text("Voir les modifications"), findsOneWidget);
    expect(find.byType(DictationDiffText), findsNothing);
  });

  testWidgets("le toggle affiche le diff brut/nettoyé", (tester) async {
    // Arrange
    final notifier = _StubDictation(_readyState());
    await _pumpPage(tester, notifier);

    // Act
    await tester.tap(find.text("Voir les modifications"));
    await tester.pump();

    // Assert
    expect(find.byType(DictationDiffText), findsOneWidget);
    expect(find.text("Masquer les modifications"), findsOneWidget);
  });
}

DictationReady _readyState() {
  return DictationReady(
    uid: "session-1",
    createdAt: DateTime(2026),
    rawText: "bonjour le monde",
    cleanedText: "Bonjour le monde.",
    wordCount: 3,
    wpm: 90,
    durationSeconds: 2,
  );
}

Future<void> _pumpPage(WidgetTester tester, _StubDictation notifier) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [dictationProvider.overrideWith(() => notifier)],
      child: const MaterialApp(
        locale: Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: DictationPage(),
      ),
    ),
  );
}

class _StubDictation extends Dictation {
  _StubDictation(this.initial);

  final DictationState initial;

  int startCount = 0;
  int stopCount = 0;
  int preloadCount = 0;
  TransformType? lastTransform;

  @override
  DictationState build() => initial;

  @override
  Future<void> preload() async => preloadCount++;

  @override
  Future<void> start() async => startCount++;

  @override
  Future<void> stop() async => stopCount++;

  @override
  Future<void> transform(TransformType type) async => lastTransform = type;
}
