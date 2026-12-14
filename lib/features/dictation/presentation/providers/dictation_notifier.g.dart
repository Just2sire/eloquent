// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dictation_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Orchestre le pipeline de dictée : capture, transcription, nettoyage,
/// sauvegarde, puis transformation à la demande.

@ProviderFor(Dictation)
final dictationProvider = DictationProvider._();

/// Orchestre le pipeline de dictée : capture, transcription, nettoyage,
/// sauvegarde, puis transformation à la demande.
final class DictationProvider
    extends $NotifierProvider<Dictation, DictationState> {
  /// Orchestre le pipeline de dictée : capture, transcription, nettoyage,
  /// sauvegarde, puis transformation à la demande.
  DictationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictationHash();

  @$internal
  @override
  Dictation create() => Dictation();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DictationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DictationState>(value),
    );
  }
}

String _$dictationHash() => r'caf2e9a5bb2f71bf9ff5c7cbe670c4099e89fe90';

/// Orchestre le pipeline de dictée : capture, transcription, nettoyage,
/// sauvegarde, puis transformation à la demande.

abstract class _$Dictation extends $Notifier<DictationState> {
  DictationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DictationState, DictationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DictationState, DictationState>,
              DictationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
