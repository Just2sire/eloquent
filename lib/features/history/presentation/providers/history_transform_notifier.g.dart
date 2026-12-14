// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_transform_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier de post-traitement pour une session de l'historique.
///
/// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
/// instance, créée à la demande et détruite à la navigation retour.

@ProviderFor(HistoryTransform)
final historyTransformProvider = HistoryTransformFamily._();

/// Notifier de post-traitement pour une session de l'historique.
///
/// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
/// instance, créée à la demande et détruite à la navigation retour.
final class HistoryTransformProvider
    extends $NotifierProvider<HistoryTransform, HistoryTransformState> {
  /// Notifier de post-traitement pour une session de l'historique.
  ///
  /// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
  /// instance, créée à la demande et détruite à la navigation retour.
  HistoryTransformProvider._({
    required HistoryTransformFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'historyTransformProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$historyTransformHash();

  @override
  String toString() {
    return r'historyTransformProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  HistoryTransform create() => HistoryTransform();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryTransformState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryTransformState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is HistoryTransformProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historyTransformHash() => r'9a71d2a44fcbd84e97948592d0f51960c6059fb6';

/// Notifier de post-traitement pour une session de l'historique.
///
/// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
/// instance, créée à la demande et détruite à la navigation retour.

final class HistoryTransformFamily extends $Family
    with
        $ClassFamilyOverride<
          HistoryTransform,
          HistoryTransformState,
          HistoryTransformState,
          HistoryTransformState,
          String
        > {
  HistoryTransformFamily._()
    : super(
        retry: null,
        name: r'historyTransformProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Notifier de post-traitement pour une session de l'historique.
  ///
  /// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
  /// instance, créée à la demande et détruite à la navigation retour.

  HistoryTransformProvider call(String uid) =>
      HistoryTransformProvider._(argument: uid, from: this);

  @override
  String toString() => r'historyTransformProvider';
}

/// Notifier de post-traitement pour une session de l'historique.
///
/// Paramétré par [uid] pour que chaque page de détail dispose de sa propre
/// instance, créée à la demande et détruite à la navigation retour.

abstract class _$HistoryTransform extends $Notifier<HistoryTransformState> {
  late final _$args = ref.$arg as String;
  String get uid => _$args;

  HistoryTransformState build(String uid);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HistoryTransformState, HistoryTransformState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HistoryTransformState, HistoryTransformState>,
              HistoryTransformState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
