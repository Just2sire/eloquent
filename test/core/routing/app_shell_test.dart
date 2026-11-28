import "package:eloquent/core/routing/index.dart";
import "package:eloquent/features/dictation/presentation/providers/index.dart";
import "package:eloquent/features/settings/presentation/pages/settings_page.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

void main() {
  testWidgets("la racine ouvre la dictée avec quatre onglets", (tester) async {
    // Arrange
    await _pumpApp(tester);

    // Act
    await tester.pumpAndSettle();

    // Assert
    expect(find.text("Prêt à dicter"), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
  });

  testWidgets("l'onglet Réglages affiche l'écran des paramètres", (
    tester,
  ) async {
    // Arrange
    await _pumpApp(tester);
    await tester.pumpAndSettle();

    // Act
    await tester.tap(find.text("Réglages"));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(SettingsPage), findsOneWidget);
  });
}

Future<void> _pumpApp(WidgetTester tester) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [dictationProvider.overrideWith(_StubDictation.new)],
      child: MaterialApp.router(
        locale: const Locale("fr"),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerConfig: router(),
      ),
    ),
  );
}

/// Notifier de dictée inerte : la navigation n'a pas besoin des modèles.
class _StubDictation extends Dictation {
  @override
  DictationState build() => const DictationIdle();

  @override
  Future<void> preload() async {}
}
