import "package:eloquent/features/ai/data/datasources/index.dart";
import "package:eloquent/features/ai/domain/enums/index.dart";
import "package:eloquent/features/ai/presentation/providers/device_capability_providers.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";

class _FixedProbe extends DeviceCapabilityProbe {
  @override
  Future<DeviceTier> detectTier() async => DeviceTier.tier3;
}

void main() {
  group("detectedTier", () {
    test("expose le palier de la sonde", () async {
      // Arrange
      final container = ProviderContainer.test(
        overrides: [
          deviceCapabilityProbeProvider.overrideWithValue(_FixedProbe()),
        ],
      );

      // Act
      final tier = await container.read(detectedTierProvider.future);

      // Assert
      expect(tier, DeviceTier.tier3);
    });
  });
}
