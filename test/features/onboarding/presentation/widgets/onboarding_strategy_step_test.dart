import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/onboarding/presentation/widgets/onboarding_strategy_step.dart";
import "package:eloquent/l10n/app_localizations.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

Future<void> _pump(
  WidgetTester tester, {
  required bool singleAvailable,
  required MemoryFit? fit,
  required ValueChanged<ModelStrategy> onSelected,
}) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale("fr"),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Scaffold(
        body: OnboardingStrategyStep(
          selected: ModelStrategy.dual,
          onSelected: onSelected,
          onContinue: () {},
          singleAvailable: singleAvailable,
          singleMemoryFit: fit,
        ),
      ),
    ),
  );
}

void main() {
  group("OnboardingStrategyStep", () {
    testWidgets("affiche les deux stratégies", (tester) async {
      // Arrange / Act
      await _pump(
        tester,
        singleAvailable: true,
        fit: MemoryFit.comfortable,
        onSelected: (_) {},
      );

      // Assert
      expect(find.text("Deux modèles dédiés"), findsOneWidget);
      expect(find.text("Un modèle polyvalent"), findsOneWidget);
    });

    testWidgets("sélectionne le mode single quand il est disponible", (
      tester,
    ) async {
      // Arrange
      ModelStrategy? chosen;
      await _pump(
        tester,
        singleAvailable: true,
        fit: MemoryFit.comfortable,
        onSelected: (strategy) => chosen = strategy,
      );

      // Act
      await tester.tap(find.text("Un modèle polyvalent"));

      // Assert
      expect(chosen, ModelStrategy.single);
    });

    testWidgets("mode single indisponible : non sélectionnable + message", (
      tester,
    ) async {
      // Arrange
      ModelStrategy? chosen;
      await _pump(
        tester,
        singleAvailable: false,
        fit: null,
        onSelected: (strategy) => chosen = strategy,
      );

      // Act
      await tester.tap(find.text("Un modèle polyvalent"));

      // Assert
      expect(chosen, isNull);
      expect(
        find.text(
          "Cet appareil n'a pas assez de mémoire pour le modèle polyvalent.",
        ),
        findsOneWidget,
      );
    });

    testWidgets("RAM insuffisante : avertit et bloque la sélection", (
      tester,
    ) async {
      // Arrange
      ModelStrategy? chosen;
      await _pump(
        tester,
        singleAvailable: true,
        fit: MemoryFit.insufficient,
        onSelected: (strategy) => chosen = strategy,
      );

      // Act
      await tester.tap(find.text("Un modèle polyvalent"));

      // Assert
      expect(chosen, isNull);
      expect(
        find.text("Mémoire disponible insuffisante pour ce modèle."),
        findsOneWidget,
      );
    });
  });
}
