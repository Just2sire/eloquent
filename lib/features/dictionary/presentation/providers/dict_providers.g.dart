// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dict_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Source de données Isar du dictionnaire.

@ProviderFor(dictLocalDataSource)
final dictLocalDataSourceProvider = DictLocalDataSourceProvider._();

/// Source de données Isar du dictionnaire.

final class DictLocalDataSourceProvider
    extends
        $FunctionalProvider<
          DictLocalDataSource,
          DictLocalDataSource,
          DictLocalDataSource
        >
    with $Provider<DictLocalDataSource> {
  /// Source de données Isar du dictionnaire.
  DictLocalDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictLocalDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictLocalDataSourceHash();

  @$internal
  @override
  $ProviderElement<DictLocalDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DictLocalDataSource create(Ref ref) {
    return dictLocalDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DictLocalDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DictLocalDataSource>(value),
    );
  }
}

String _$dictLocalDataSourceHash() =>
    r'aa81b31827567855c077d309a1c57aa92ab7528a';

/// Repository d'accès au dictionnaire personnalisé.

@ProviderFor(dictRepository)
final dictRepositoryProvider = DictRepositoryProvider._();

/// Repository d'accès au dictionnaire personnalisé.

final class DictRepositoryProvider
    extends $FunctionalProvider<DictRepository, DictRepository, DictRepository>
    with $Provider<DictRepository> {
  /// Repository d'accès au dictionnaire personnalisé.
  DictRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictRepositoryHash();

  @$internal
  @override
  $ProviderElement<DictRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DictRepository create(Ref ref) {
    return dictRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DictRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DictRepository>(value),
    );
  }
}

String _$dictRepositoryHash() => r'538ba0098c699b440f623f357d333ebff33b9092';

/// Mots personnalisés, triés alphabétiquement.

@ProviderFor(Dict)
final dictProvider = DictProvider._();

/// Mots personnalisés, triés alphabétiquement.
final class DictProvider extends $AsyncNotifierProvider<Dict, List<DictEntry>> {
  /// Mots personnalisés, triés alphabétiquement.
  DictProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dictProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dictHash();

  @$internal
  @override
  Dict create() => Dict();
}

String _$dictHash() => r'15c64c99a332acfc1091b6b45666c6e5fb073b00';

/// Mots personnalisés, triés alphabétiquement.

abstract class _$Dict extends $AsyncNotifier<List<DictEntry>> {
  FutureOr<List<DictEntry>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<DictEntry>>, List<DictEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<DictEntry>>, List<DictEntry>>,
              AsyncValue<List<DictEntry>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Mots bruts à injecter dans les prompts LLM.

@ProviderFor(customWords)
final customWordsProvider = CustomWordsProvider._();

/// Mots bruts à injecter dans les prompts LLM.

final class CustomWordsProvider
    extends $FunctionalProvider<List<String>, List<String>, List<String>>
    with $Provider<List<String>> {
  /// Mots bruts à injecter dans les prompts LLM.
  CustomWordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'customWordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$customWordsHash();

  @$internal
  @override
  $ProviderElement<List<String>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<String> create(Ref ref) {
    return customWords(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$customWordsHash() => r'a26e62a04de6381dbebf3b9afb89a347b8230ded';
