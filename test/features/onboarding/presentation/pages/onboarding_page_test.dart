import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/index.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/onboarding/domain/entities/onboarding_status.dart";
import "package:eloquent/features/onboarding/presentation/pages/onboarding_page.dart";
import "package:eloquent/features/onboarding/presentation/providers/onboarding_providers.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/domain/repositories/index.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("l'accueil rappelle que la dictée reste sur l'appareil", (
    tester,
  ) async {
    // Arrange
    await _pumpPage(tester);

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(
      find.text("Ta dictée reste sur ton téléphone"),
      findsOneWidget,
    );
  });

  testWidgets("« Commencer » affiche le choix de langue", (tester) async {
    // Arrange
    await _pumpPage(tester);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Commencer"));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Français"), findsOneWidget);
    expect(find.text("English"), findsOneWidget);
  });

  testWidgets("le choix de langue est enregistré immédiatement", (
    tester,
  ) async {
    // Arrange
    final repository = _FakeSettingsRepository();
    await _pumpPage(tester, settings: repository);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Commencer"));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("English"));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.stored.asrLanguage, DictationLanguage.en);
  });

  testWidgets("après la langue vient le choix du moteur", (tester) async {
    // Arrange
    await _pumpPage(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Commencer"));
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Continuer"));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Deux modèles dédiés"), findsOneWidget);
    expect(find.text("Un modèle polyvalent"), findsOneWidget);
  });

  testWidgets("« Continuer » affiche l'étape de téléchargement", (
    tester,
  ) async {
    // Arrange
    await _pumpPage(tester);
    await _goToDownload(tester);

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Modèles locaux"), findsOneWidget);
    expect(find.text("Télécharger les modèles"), findsOneWidget);
  });

  testWidgets("le bouton de téléchargement lance la préparation", (
    tester,
  ) async {
    // Arrange
    final onboarding = _StubOnboarding(const OnboardingIdle());
    await _pumpPage(tester, onboarding: onboarding);
    await _goToDownload(tester);

    // Act
    await tester.tap(find.text("Télécharger les modèles"));
    await tester.pumpAndSettle();

    // Assert
    expect(onboarding.startCount, 1);
  });

  testWidgets("la progression affiche le pourcentage et le modèle courant", (
    tester,
  ) async {
    // Arrange
    final onboarding = _StubOnboarding(
      const OnboardingDownloading(
        modelName: "Zipformer FR (streaming)",
        modelIndex: 1,
        modelCount: 2,
        progress: 0.42,
        downloadedBytes: 400000000,
        totalBytes: 1000000000,
      ),
    );
    await _pumpPage(tester, onboarding: onboarding);
    await _goToDownload(tester);

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("42 %"), findsOneWidget);
    expect(find.text("Modèle 1 sur 2"), findsOneWidget);
  });

  testWidgets("un échec affiche un message générique et propose de réessayer", (
    tester,
  ) async {
    // Arrange
    final onboarding = _StubOnboarding(
      const OnboardingFailed(message: "socket closed"),
    );
    await _pumpPage(tester, onboarding: onboarding);
    await _goToDownload(tester);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Réessayer"));
    await tester.pumpAndSettle();

    // Assert
    expect(onboarding.startCount, 1);
    expect(
      find.text(
        "Le téléchargement a échoué. Vérifie ta connexion et réessaie.",
      ),
      findsOneWidget,
    );
    expect(find.text("socket closed"), findsNothing);
  });
}

/// Traverse l'accueil, la langue puis le choix du moteur jusqu'au
/// téléchargement.
Future<void> _goToDownload(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.tap(find.text("Commencer"));
  await tester.pumpAndSettle();
  // Langue → choix du moteur.
  await tester.tap(find.text("Continuer"));
  await tester.pumpAndSettle();
  // Choix du moteur → téléchargement.
  await tester.tap(find.text("Continuer"));
  await tester.pumpAndSettle();
}

Future<void> _pumpPage(
  WidgetTester tester, {
  Onboarding? onboarding,
  _FakeSettingsRepository? settings,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingProvider.overrideWith(
          () => onboarding ?? _StubOnboarding(const OnboardingIdle()),
        ),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? _FakeSettingsRepository(),
        ),
        detectedTierProvider.overrideWith((ref) => DeviceTier.tier2),
      ],
      child: const MaterialApp(
        locale: Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: OnboardingPage(),
      ),
    ),
  );
}

/// Notifier de préparation qui enregistre les démarrages sans disque.
class _StubOnboarding extends Onboarding {
  _StubOnboarding(this.initial);

  final OnboardingStatus initial;

  int startCount = 0;

  @override
  OnboardingStatus build() => initial;

  @override
  Future<void> start({required AppLocalizations l10n}) async => startCount++;
}

class _FakeSettingsRepository implements SettingsRepository {
  AppSettings stored = const AppSettings();

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async {
    stored = settings;
  }

  @override
  Future<void> reset() async {
    stored = const AppSettings();
  }
}
