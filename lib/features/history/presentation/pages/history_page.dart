import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../../shared/presentation/widgets/others/index.dart";
import "../../domain/entities/index.dart";
import "../providers/history_providers.dart";
import "../widgets/index.dart";

/// Liste des dictées enregistrées, de la plus récente à la plus ancienne.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);
    final filtered = ref.watch(filteredSessionsProvider);
    final query = ref.watch(historySearchQueryProvider);

    return AppScaffold(
      appBar: AppBar(
        title: Text(context.l10n.historyTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _SearchBar(
            value: query,
            onChanged: (v) =>
                ref.read(historySearchQueryProvider.notifier).query = v,
            onClear: ref.read(historySearchQueryProvider.notifier).clear,
          ),
        ),
      ),
      body: state.when(
        data: (_) => _SessionList(
          sessions: filtered,
          query: query,
          onRefresh: notifier.refresh,
          onOpen: (uid) => context.go("/history/$uid"),
          onDelete: (uid) => _delete(context, notifier, uid),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorView(onRetry: notifier.refresh),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    History notifier,
    String uid,
  ) async {
    await notifier.delete(uid);
    if (!context.mounted) return;
    context.showSnackBar(context.l10n.historyDeletedMessage);
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.value,
    required this.onChanged,
    required this.onClear,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: l10n.historySearchHint,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: value.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: onClear,
                  tooltip: l10n.commonClose,
                )
              : null,
          isDense: true,
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerLow,
          border: const OutlineInputBorder(
            borderRadius: AppSpacing.roundedLg,
            borderSide: BorderSide.none,
          ),
          contentPadding: AppSpacing.insetHMd,
        ),
      ),
    );
  }
}

class _SessionList extends StatelessWidget {
  const _SessionList({
    required this.sessions,
    required this.query,
    required this.onRefresh,
    required this.onOpen,
    required this.onDelete,
  });

  final List<TranscriptionSession> sessions;
  final String query;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: sessions.isEmpty
          ? query.isNotEmpty
              ? _NoResults(query: query)
              : const _EmptyList()
          : ListView.separated(
              padding: AppSpacing.insetVXs,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: sessions.length,
              separatorBuilder: (context, index) => AppSpacing.gapVMd,
              itemBuilder: (context, index) {
                final session = sessions[index];

                return AppFadeSlideIn(
                  delay: kStaggerInterval * (index.clamp(0, 8)),
                  child: HistorySessionTile(
                    session: session,
                    onTap: () => onOpen(session.uid),
                    onDismissed: () => onDelete(session.uid),
                  ),
                );
              },
            ),
    );
  }
}

/// Historique vide, posé dans une liste pour garder le pull-to-refresh.
class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: context.screenHeight * 0.6, child: const _EmptyView()),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.history_rounded,
            size: AppSpacing.iconXxxl,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.historyEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          AppSpacing.gapVSm,
          Text(
            l10n.historyEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: AppSpacing.iconXxl,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.historySearchNoResults(query),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: AppSpacing.iconXxl,
            color: theme.colorScheme.error,
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.historyErrorBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapVXl,
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}
