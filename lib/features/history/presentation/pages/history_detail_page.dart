import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../domain/entities/index.dart";
import "../providers/history_providers.dart";

/// Détail d'une session enregistrée : texte nettoyé, texte brut et actions.
class HistoryDetailPage extends ConsumerWidget {
  const HistoryDetailPage({required this.uid, super.key});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(historySessionProvider(uid));

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.historyDetailTitle)),
      scrollable: true,
      body: state.when(
        data: (session) => session == null
            ? const _MissingView()
            : _SessionDetail(
                session: session,
                onDelete: () => _delete(context, ref, session.uid),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorView(
          onRetry: () => ref.invalidate(historySessionProvider(uid)),
        ),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String uid,
  ) async {
    final l10n = context.l10n;
    final confirmed = await context.showConfirmDialog(
      title: l10n.historyDeleteAction,
      content: l10n.historyDeleteConfirmBody,
      confirmLabel: l10n.historyDeleteAction,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    await ref.read(historyProvider.notifier).delete(uid);
    if (!context.mounted) return;

    context
      ..showSnackBar(l10n.historyDeletedMessage)
      ..pop();
  }
}

class _SessionDetail extends StatelessWidget {
  const _SessionDetail({required this.session, required this.onDelete});

  final TranscriptionSession session;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final variant = theme.colorScheme.onSurfaceVariant;
    final hasRawText = session.rawText.trim() != session.cleanedText.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.formatDateTime(session.createdAt),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        AppSpacing.gapVXs,
        Text(
          _statsLine(context, session),
          style: theme.textTheme.bodySmall?.copyWith(color: variant),
        ),
        AppSpacing.gapVXl,
        Text(l10n.historyCleanedTitle, style: theme.textTheme.labelLarge),
        AppSpacing.gapVSm,
        _TextSurface(child: SelectableText(session.cleanedText)),
        if (hasRawText) ...[
          AppSpacing.gapVXl,
          Text(l10n.historyRawTitle, style: theme.textTheme.labelLarge),
          AppSpacing.gapVSm,
          _TextSurface(child: SelectableText(session.rawText)),
        ],
        AppSpacing.gapVXl,
        FilledButton.icon(
          onPressed: () => _copy(context, session.cleanedText),
          icon: const Icon(Icons.copy_rounded),
          label: Text(l10n.dictationCopyAction),
        ),
        AppSpacing.gapVSm,
        OutlinedButton.icon(
          onPressed: onDelete,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: Text(l10n.historyDeleteAction),
        ),
      ],
    );
  }

  /// Ligne chiffrée : mots, durée et débit de la session.
  String _statsLine(BuildContext context, TranscriptionSession session) {
    final l10n = context.l10n;
    final words = l10n.dictationWordCount(session.wordCount);
    final duration = l10n.dictationDurationLabel(session.durationSeconds);
    final wpm = l10n.dictationWpmLabel(session.wpm.round().toString());

    return "$words · $duration · $wpm";
  }

  Future<void> _copy(BuildContext context, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    context.showSnackBar(context.l10n.dictationCopiedMessage);
  }
}

class _MissingView extends StatelessWidget {
  const _MissingView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: AppSpacing.insetVX(AppSpacing.xxxl),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: AppSpacing.iconXxl,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          AppSpacing.gapVXl,
          Text(
            context.l10n.historyNotFoundBody,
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

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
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
    );
  }
}

/// Zone de texte encadrée, lisible sur le fond de la page.
class _TextSurface extends StatelessWidget {
  const _TextSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: AppSpacing.insetLg,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppSpacing.roundedLg,
      ),
      child: child,
    );
  }
}
