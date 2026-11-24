import "package:eloquent/core/theme/app_colors.dart";
import "package:eloquent/core/theme/app_theme.dart";
import "package:eloquent/shared/presentation/widgets/others/app_gradient_background.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

LinearGradient _baseGradient(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.byKey(AppGradientBackground.baseKey),
  );
  return (box.decoration as BoxDecoration).gradient! as LinearGradient;
}

Future<void> _pump(WidgetTester tester, {required bool dark}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const Scaffold(body: AppGradientBackground(child: Text("contenu"))),
    ),
  );
}

void main() {
  group("AppGradientBackground", () {
    testWidgets("affiche son enfant", (tester) async {
      // Arrange / Act
      await _pump(tester, dark: false);

      // Assert
      expect(find.text("contenu"), findsOneWidget);
    });

    testWidgets("utilise les stops clairs en mode clair", (tester) async {
      // Arrange / Act
      await _pump(tester, dark: false);

      // Assert
      expect(_baseGradient(tester).colors, AppColors.pageAmbientLight);
    });

    testWidgets("utilise les stops sombres en mode sombre", (tester) async {
      // Arrange / Act
      await _pump(tester, dark: true);

      // Assert
      expect(_baseGradient(tester).colors, AppColors.pageAmbientDark);
    });
  });
}
