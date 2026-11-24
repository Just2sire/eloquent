import "package:eloquent/shared/presentation/widgets/others/app_dots_loader.dart";
import "package:eloquent/shared/presentation/widgets/others/app_fade_slide_in.dart";
import "package:eloquent/shared/presentation/widgets/others/app_pressable.dart";
import "package:eloquent/shared/presentation/widgets/others/app_staggered.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  group("AppFadeSlideIn", () {
    testWidgets("affiche son enfant et l'anime par défaut", (tester) async {
      // Arrange / Act
      await _pump(tester, const AppFadeSlideIn(child: Text("salut")));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text("salut"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppFadeSlideIn),
          matching: find.byType(FadeTransition),
        ),
        findsOneWidget,
      );
    });

    testWidgets("rend l'enfant sans animation si réduites", (tester) async {
      // Arrange / Act
      await _pump(
        tester,
        const AppFadeSlideIn(child: Text("salut")),
        reduceMotion: true,
      );

      // Assert
      expect(find.text("salut"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppFadeSlideIn),
          matching: find.byType(FadeTransition),
        ),
        findsNothing,
      );
    });
  });

  group("AppStaggered", () {
    testWidgets("affiche tous les enfants", (tester) async {
      // Arrange / Act
      await _pump(
        tester,
        const AppStaggered(children: [Text("un"), Text("deux"), Text("trois")]),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.text("un"), findsOneWidget);
      expect(find.text("deux"), findsOneWidget);
      expect(find.text("trois"), findsOneWidget);
    });
  });

  group("AppDotsLoader", () {
    testWidgets("anime un point par position par défaut", (tester) async {
      // Arrange / Act
      await _pump(tester, const AppDotsLoader(count: 3));
      await tester.pump();

      // Assert : un AnimatedBuilder par point en mode animé.
      expect(
        find.descendant(
          of: find.byType(AppDotsLoader),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNWidgets(3),
      );
    });

    testWidgets("points statiques si animations réduites", (tester) async {
      // Arrange / Act
      await _pump(tester, const AppDotsLoader(count: 3), reduceMotion: true);
      await tester.pump();

      // Assert
      expect(find.byType(AppDotsLoader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppDotsLoader),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );
    });
  });

  group("AppPressable", () {
    testWidgets("l'appui déclenche le rappel", (tester) async {
      // Arrange
      var tapped = false;
      await _pump(
        tester,
        AppPressable(onTap: () => tapped = true, child: const Text("appuie")),
      );

      // Act
      await tester.tap(find.text("appuie"));
      await tester.pumpAndSettle();

      // Assert
      expect(tapped, isTrue);
    });
  });
}
