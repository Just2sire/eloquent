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

    return AppScaffold(
      appBar: AppBar(title: Text(context.l10n.historyTitle)),
      body: state.when(
        data: (sessions) => _SessionList(
          sessions: sessions,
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

class _SessionList extends StatelessWidget {
  const _SessionList({
    required this.sessions,
    required this.onRefresh,
    required this.onOpen,
    required this.onDelete,
  });

  final List<TranscriptionSession> sessions;
  final Future<void> Function() onRefresh;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: sessions.isEmpty
          ? const _EmptyList()
          : ListView.separated(
              padding: AppSpacing.insetVXs,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: sessions.length,
              separatorBuilder: (context, index) => AppSpacing.gapVMd,
              itemBuilder: (context, index) {
                final session = sessions[index];

                return AppFadeSlideIn(
                  // Entrée en cascade, plafonnée pour les longues listes.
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
