import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/device_capability_providers.dart";
import "package:eloquent/features/dictation/domain/enums/index.dart";
import "package:eloquent/features/settings/domain/entities/index.dart";
import "package:eloquent/features/settings/domain/repositories/index.dart";
import "package:eloquent/features/settings/presentation/pages/settings_page.dart";
import "package:eloquent/features/settings/presentation/providers/settings_providers.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

class _FakeProbe extends DeviceCapabilityProbe {
  _FakeProbe(this.availableMb);

  final int availableMb;

  @override
  Future<int> getAvailableRamMb() async => availableMb;
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository(this.stored);

  AppSettings stored;
  int resetCount = 0;

  @override
  Future<AppSettings> load() async => stored;

  @override
  Future<void> save(AppSettings settings) async => stored = settings;

  @override
  Future<void> reset() async {
    resetCount++;
    stored = const AppSettings();
  }
}

Future<_FakeSettingsRepository> _pumpPage(
  WidgetTester tester, {
  AppSettings initial = const AppSettings(),
  int availableMb = 1000,
}) async {
  await tester.binding.setSurfaceSize(const Size(400, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  final repository = _FakeSettingsRepository(initial);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
        deviceCapabilityProbeProvider.overrideWithValue(
          _FakeProbe(availableMb),
        ),
      ],
      child: const MaterialApp(
        locale: Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: SettingsPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets("affiche les sections de réglages", (tester) async {
    // Arrange / Act
    await _pumpPage(tester);

    // Assert
    expect(find.text("Dictée"), findsOneWidget);
    expect(find.text("Moteur"), findsOneWidget);
    expect(find.text("Avancé"), findsOneWidget);
  });

  testWidgets("changer la langue persiste le choix", (tester) async {
    // Arrange
    final repository = await _pumpPage(tester);

    // Act
    await tester.tap(find.text("English"));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.stored.asrLanguage, DictationLanguage.en);
  });

  testWidgets("basculer le nettoyage automatique persiste", (tester) async {
    // Arrange
    final repository = await _pumpPage(tester);

    // Act
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.stored.autoClean, isFalse);
  });

  testWidgets("choisir le mode single le persiste quand il est possible", (
    tester,
  ) async {
    // Arrange : Tier 2 + RAM large → single disponible.
    final repository = await _pumpPage(
      tester,
      initial: const AppSettings(tier: DeviceTier.tier2),
      availableMb: 8000,
    );

    // Act
    await tester.tap(find.text("Un modèle polyvalent"));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.stored.modelStrategy, ModelStrategy.single);
  });

  testWidgets("le mode single reste bloqué sur un palier trop faible", (
    tester,
  ) async {
    // Arrange : Tier 1 (défaut) ne propose pas le single.
    final repository = await _pumpPage(tester);

    // Act
    await tester.tap(find.text("Un modèle polyvalent"));
    await tester.pumpAndSettle();

    // Assert
    expect(repository.stored.modelStrategy, ModelStrategy.dual);
    expect(
      find.text(
        "Cet appareil n'a pas assez de mémoire pour le modèle polyvalent.",
      ),
      findsOneWidget,
    );
  });

  testWidgets("réinitialiser les réglages après confirmation", (tester) async {
    // Arrange
    final repository = await _pumpPage(tester);

    // Act
    await tester.tap(find.text("Réinitialiser les réglages"));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(ElevatedButton, "Réinitialiser les réglages"),
    );
    await tester.pumpAndSettle();

    // Assert
    expect(repository.resetCount, 1);
  });
}
