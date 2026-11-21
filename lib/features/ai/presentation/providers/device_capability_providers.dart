import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../data/datasources/index.dart";
import "../../domain/enums/index.dart";

part "device_capability_providers.g.dart";

/// Sonde matérielle de l'appareil.
@Riverpod(keepAlive: true)
DeviceCapabilityProbe deviceCapabilityProbe(Ref ref) {
  return DeviceCapabilityProbe();
}

/// Palier matériel détecté une fois pour toute la vie de l'application.
@Riverpod(keepAlive: true)
Future<DeviceTier> detectedTier(Ref ref) {
  return ref.watch(deviceCapabilityProbeProvider).detectTier();
}
