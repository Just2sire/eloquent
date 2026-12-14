// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Source de données Isar de l'historique.

@ProviderFor(historyLocalDataSource)
final historyLocalDataSourceProvider = HistoryLocalDataSourceProvider._();

/// Source de données Isar de l'historique.

final class HistoryLocalDataSourceProvider
    extends
        $FunctionalProvider<
          HistoryLocalDataSource,
          HistoryLocalDataSource,
          HistoryLocalDataSource
        >
    with $Provider<HistoryLocalDataSource> {
  /// Source de données Isar de l'historique.
  HistoryLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<HistoryLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HistoryLocalDataSource create(Ref ref) {
    return historyLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryLocalDataSource>(value),
    );
  }
}

String _$historyLocalDataSourceHash() =>
    r'33e71f61ede926836a9c353852139660ccc5be4c';

/// Repository d'accès à l'historique des dictées.

@ProviderFor(historyRepository)
final historyRepositoryProvider = HistoryRepositoryProvider._();

/// Repository d'accès à l'historique des dictées.

final class HistoryRepositoryProvider
    extends
        $FunctionalProvider<
          HistoryRepository,
          HistoryRepository,
          HistoryRepository
        >
    with $Provider<HistoryRepository> {
  /// Repository d'accès à l'historique des dictées.
  HistoryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyRepositoryHash();

  @$internal
  @override
  $ProviderElement<HistoryRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  HistoryRepository create(Ref ref) {
    return historyRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HistoryRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HistoryRepository>(value),
    );
  }
}

String _$historyRepositoryHash() => r'9b1340f873d56b9e55f2183c372b68db0e272ef1';

/// Sessions de dictée, de la plus récente à la plus ancienne.

@ProviderFor(History)
final historyProvider = HistoryProvider._();

/// Sessions de dictée, de la plus récente à la plus ancienne.
final class HistoryProvider
    extends $AsyncNotifierProvider<History, List<TranscriptionSession>> {
  /// Sessions de dictée, de la plus récente à la plus ancienne.
  HistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historyHash();

  @$internal
  @override
  History create() => History();
}

String _$historyHash() => r'cce7012181ee8a97ab5b7f9334ea5b4ba66da1f4';

/// Sessions de dictée, de la plus récente à la plus ancienne.

abstract class _$History extends $AsyncNotifier<List<TranscriptionSession>> {
  FutureOr<List<TranscriptionSession>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<TranscriptionSession>>,
              List<TranscriptionSession>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<TranscriptionSession>>,
                List<TranscriptionSession>
              >,
              AsyncValue<List<TranscriptionSession>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Requête de recherche courante dans l'historique.

@ProviderFor(HistorySearchQuery)
final historySearchQueryProvider = HistorySearchQueryProvider._();

/// Requête de recherche courante dans l'historique.
final class HistorySearchQueryProvider
    extends $NotifierProvider<HistorySearchQuery, String> {
  /// Requête de recherche courante dans l'historique.
  HistorySearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'historySearchQueryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$historySearchQueryHash();

  @$internal
  @override
  HistorySearchQuery create() => HistorySearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$historySearchQueryHash() =>
    r'b8618479c0cbb60140f3f7f6a367ddaf85020a55';

/// Requête de recherche courante dans l'historique.

abstract class _$HistorySearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Sessions filtrées par la requête de recherche.

@ProviderFor(filteredSessions)
final filteredSessionsProvider = FilteredSessionsProvider._();

/// Sessions filtrées par la requête de recherche.

final class FilteredSessionsProvider
    extends
        $FunctionalProvider<
          List<TranscriptionSession>,
          List<TranscriptionSession>,
          List<TranscriptionSession>
        >
    with $Provider<List<TranscriptionSession>> {
  /// Sessions filtrées par la requête de recherche.
  FilteredSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredSessionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredSessionsHash();

  @$internal
  @override
  $ProviderElement<List<TranscriptionSession>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TranscriptionSession> create(Ref ref) {
    return filteredSessions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TranscriptionSession> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TranscriptionSession>>(value),
    );
  }
}

String _$filteredSessionsHash() => r'cf85e73524b838c3558928783e0b064162fae306';

/// Session isolée pour la page de détail ; se rafraîchit avec l'historique.

@ProviderFor(historySession)
final historySessionProvider = HistorySessionFamily._();

/// Session isolée pour la page de détail ; se rafraîchit avec l'historique.

final class HistorySessionProvider
    extends
        $FunctionalProvider<
          AsyncValue<TranscriptionSession?>,
          TranscriptionSession?,
          FutureOr<TranscriptionSession?>
        >
    with
        $FutureModifier<TranscriptionSession?>,
        $FutureProvider<TranscriptionSession?> {
  /// Session isolée pour la page de détail ; se rafraîchit avec l'historique.
  HistorySessionProvider._({
    required HistorySessionFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'historySessionProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$historySessionHash();

  @override
  String toString() {
    return r'historySessionProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TranscriptionSession?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TranscriptionSession?> create(Ref ref) {
    final argument = this.argument as String;
    return historySession(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is HistorySessionProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$historySessionHash() => r'8cabda0ac61b7d2a32277a9b0904397e0abc579b';

/// Session isolée pour la page de détail ; se rafraîchit avec l'historique.

final class HistorySessionFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TranscriptionSession?>, String> {
  HistorySessionFamily._()
    : super(
        retry: null,
        name: r'historySessionProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Session isolée pour la page de détail ; se rafraîchit avec l'historique.

  HistorySessionProvider call(String uid) =>
      HistorySessionProvider._(argument: uid, from: this);

  @override
  String toString() => r'historySessionProvider';
}
