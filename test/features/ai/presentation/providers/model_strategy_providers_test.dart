import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/device_capability_providers.dart";
import "package:eloquent/features/ai/presentation/providers/model_strategy_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

class _FakeProbe extends DeviceCapabilityProbe {
  _FakeProbe(this.availableMb);

  final int availableMb;

  @override
  Future<int> getAvailableRamMb() async => availableMb;
}

ProviderContainer _containerWith(int availableMb) {
  return ProviderContainer.test(
    overrides: [
      deviceCapabilityProbeProvider.overrideWithValue(_FakeProbe(availableMb)),
    ],
  );
}

void main() {
  group("singleStrategyModel", () {
    test("rien sous le palier minimal (Tier 1)", () {
      // Arrange
      final container = _containerWith(8000);

      // Act
      final model = container.read(
        singleStrategyModelProvider(DeviceTier.tier1),
      );

      // Assert
      expect(model, isNull);
    });

    test("Gemma 4 multimodal à partir du Tier 2", () {
      // Arrange
      final container = _containerWith(8000);

      // Act
      final model = container.read(
        singleStrategyModelProvider(DeviceTier.tier2),
      );

      // Assert
      expect(model?.id, "gemma-4-e2b-it");
      expect(model?.supportsAudioAsr, isTrue);
    });
  });

  group("singleStrategyMemoryFit", () {
    test("null quand le mode single n'est pas proposé (Tier 1)", () async {
      // Arrange
      final container = _containerWith(8000);

      // Act
      final fit = await container.read(
        singleStrategyMemoryFitProvider(DeviceTier.tier1).future,
      );

      // Assert
      expect(fit, isNull);
    });

    test("confortable quand la RAM dispo est large", () async {
      // Arrange
      final container = _containerWith(8000);

      // Act
      final fit = await container.read(
        singleStrategyMemoryFitProvider(DeviceTier.tier2).future,
      );

      // Assert
      expect(fit, MemoryFit.comfortable);
    });

    test("juste suffisant quand la RAM dispo est serrée", () async {
      // Arrange
      final container = _containerWith(3000);

      // Act
      final fit = await container.read(
        singleStrategyMemoryFitProvider(DeviceTier.tier2).future,
      );

      // Assert
      expect(fit, MemoryFit.tight);
    });

    test("insuffisant quand la RAM dispo est sous le besoin", () async {
      // Arrange
      final container = _containerWith(2000);

      // Act
      final fit = await container.read(
        singleStrategyMemoryFitProvider(DeviceTier.tier2).future,
      );

      // Assert
      expect(fit, MemoryFit.insufficient);
    });
  });
}
