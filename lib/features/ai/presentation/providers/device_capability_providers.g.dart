// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_capability_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sonde matérielle de l'appareil.

@ProviderFor(deviceCapabilityProbe)
final deviceCapabilityProbeProvider = DeviceCapabilityProbeProvider._();

/// Sonde matérielle de l'appareil.

final class DeviceCapabilityProbeProvider
    extends
        $FunctionalProvider<
          DeviceCapabilityProbe,
          DeviceCapabilityProbe,
          DeviceCapabilityProbe
        >
    with $Provider<DeviceCapabilityProbe> {
  /// Sonde matérielle de l'appareil.
  DeviceCapabilityProbeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceCapabilityProbeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceCapabilityProbeHash();

  @$internal
  @override
  $ProviderElement<DeviceCapabilityProbe> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceCapabilityProbe create(Ref ref) {
    return deviceCapabilityProbe(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceCapabilityProbe value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceCapabilityProbe>(value),
    );
  }
}

String _$deviceCapabilityProbeHash() =>
    r'5e897d8777a70cb15194140aa3c3d8628ffddaef';

/// Palier matériel détecté une fois pour toute la vie de l'application.

@ProviderFor(detectedTier)
final detectedTierProvider = DetectedTierProvider._();

/// Palier matériel détecté une fois pour toute la vie de l'application.

final class DetectedTierProvider
    extends
        $FunctionalProvider<
          AsyncValue<DeviceTier>,
          DeviceTier,
          FutureOr<DeviceTier>
        >
    with $FutureModifier<DeviceTier>, $FutureProvider<DeviceTier> {
  /// Palier matériel détecté une fois pour toute la vie de l'application.
  DetectedTierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'detectedTierProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$detectedTierHash();

  @$internal
  @override
  $FutureProviderElement<DeviceTier> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<DeviceTier> create(Ref ref) {
    return detectedTier(ref);
  }
}

String _$detectedTierHash() => r'135ef472cd334613bb286dfd437223bcb70c1f56';
