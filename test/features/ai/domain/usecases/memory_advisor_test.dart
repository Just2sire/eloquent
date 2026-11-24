import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/domain/usecases/memory_advisor.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  group("assessMemory", () {
    test("insuffisant quand la RAM dispo est sous le besoin", () {
      // Act
      final fit = assessMemory(requiredMb: 2000, availableMb: 1500);

      // Assert
      expect(fit, MemoryFit.insufficient);
    });

    test("juste suffisant sans la marge confortable", () {
      // Act
      final fit = assessMemory(requiredMb: 2000, availableMb: 2500);

      // Assert
      expect(fit, MemoryFit.tight);
    });

    test("confortable au-delà de la marge", () {
      // Act
      final fit = assessMemory(requiredMb: 2000, availableMb: 4000);

      // Assert
      expect(fit, MemoryFit.comfortable);
    });

    test("la RAM égale au besoin reste juste suffisante", () {
      // Act
      final fit = assessMemory(requiredMb: 2000, availableMb: 2000);

      // Assert
      expect(fit, MemoryFit.tight);
    });
  });
}
