import "package:eloquent/core/routing/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/index.dart";
import "package:eloquent/features/dictation/presentation/providers/index.dart";
import "package:eloquent/features/onboarding/domain/entities/onboarding_status.dart";
import "package:eloquent/features/onboarding/presentation/providers/onboarding_providers.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/domain/repositories/index.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("le premier lancement ouvre l'onboarding", (tester) async {
    // Arrange
    await _pumpRouter(tester, onboardingRequired: () async => true);

    // Assert
    expect(find.text("Ta dictée reste sur ton téléphone"), findsOneWidget);
    expect(find.text("Prêt à dicter"), findsNothing);
  });

  testWidgets("un premier lancement terminé ouvre la dictée", (tester) async {
    // Arrange
    await _pumpRouter(tester, onboardingRequired: () async => false);

    // Assert
    expect(find.text("Prêt à dicter"), findsOneWidget);
  });

  testWidgets("un lien vers une sous-étape ramène au début du parcours", (
    tester,
  ) async {
    // Arrange
    final navigator = await _pumpRouter(
      tester,
      onboardingRequired: () async => true,
    );

    // Act
    navigator.go("/onboarding/language");
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Ta dictée reste sur ton téléphone"), findsOneWidget);
  });

  testWidgets("la fin de l'onboarding ouvre la dictée", (tester) async {
    // Arrange
    var required = true;
    await _pumpRouter(
      tester,
      onboardingRequired: () async => required,
      onboarding: _StubOnboarding(const OnboardingReady()),
    );

    // Act
    await tester.tap(find.text("Commencer"));
    await tester.pumpAndSettle();
    // Langue → choix du moteur.
    await tester.tap(find.text("Continuer"));
    await tester.pumpAndSettle();
    // Choix du moteur → téléchargement.
    await tester.tap(find.text("Continuer"));
    await tester.pumpAndSettle();

    required = false;
    await tester.tap(find.text("Commencer à dicter"));
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Prêt à dicter"), findsOneWidget);
  });
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required Future<bool> Function() onboardingRequired,
  Onboarding? onboarding,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final navigator = router(onboardingRequired: onboardingRequired);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        onboardingProvider.overrideWith(
          () => onboarding ?? _StubOnboarding(const OnboardingIdle()),
        ),
        settingsRepositoryProvider.overrideWithValue(
          _FakeSettingsRepository(),
        ),
        detectedTierProvider.overrideWith((ref) => DeviceTier.tier2),
        dictationProvider.overrideWith(_StubDictation.new),
      ],
      child: MaterialApp.router(
        locale: const Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerConfig: navigator,
      ),
    ),
  );
  await tester.pumpAndSettle();

  return navigator;
}

/// Notifier de préparation figé sur un état, sans téléchargement réel.
class _StubOnboarding extends Onboarding {
  _StubOnboarding(this.initial);

  final OnboardingStatus initial;

  @override
  OnboardingStatus build() => initial;
}

/// Notifier de dictée inerte : la navigation n'a pas besoin des modèles.
class _StubDictation extends Dictation {
  @override
  DictationState build() => const DictationIdle();

  @override
  Future<void> preload() async {}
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
