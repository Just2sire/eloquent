import "dart:io";

import "package:flutter/services.dart" show Clipboard, ClipboardData;
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:path_provider/path_provider.dart";
import "package:share_plus/share_plus.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_colors.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../l10n/app_localizations.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../dictation/data/services/word_diff.dart";
import "../../../dictation/domain/enums/index.dart";
import "../../data/services/session_exporter.dart";
import "../../domain/entities/index.dart";
import "../providers/history_providers.dart";
import "../providers/history_transform_notifier.dart";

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

class _SessionDetail extends ConsumerStatefulWidget {
  const _SessionDetail({required this.session, required this.onDelete});

  final TranscriptionSession session;
  final VoidCallback onDelete;

  @override
  ConsumerState<_SessionDetail> createState() => _SessionDetailState();
}

class _SessionDetailState extends ConsumerState<_SessionDetail> {
  late final TextEditingController _tagController;

  @override
  void initState() {
    super.initState();
    _tagController = TextEditingController();
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _addTag(String tag) async {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;
    final current = widget.session.tags;
    if (current.contains(trimmed)) {
      _tagController.clear();
      return;
    }
    await ref
        .read(historyProvider.notifier)
        .setTags(widget.session.uid, [...current, trimmed]);
    _tagController.clear();
  }

  Future<void> _removeTag(String tag) async {
    final updated =
        widget.session.tags.where((t) => t != tag).toList(growable: false);
    await ref
        .read(historyProvider.notifier)
        .setTags(widget.session.uid, updated);
    if (!mounted) return;
    context.showSnackBar(context.l10n.historyTagRemoved);
  }

  void _showExportSheet() {
    final session = widget.session;
    final formattedDate = context.formatDateTime(session.createdAt);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => _ExportBottomSheet(
        onShareTxt: () {
          Navigator.pop(sheetCtx);
          _shareAsTxt(session, formattedDate);
        },
        onShareMarkdown: () {
          Navigator.pop(sheetCtx);
          _shareAsMd(session, formattedDate);
        },
        onCopyMarkdown: () {
          Navigator.pop(sheetCtx);
          _copyMarkdown(session, formattedDate);
        },
      ),
    );
  }

  Future<void> _shareAsTxt(
    TranscriptionSession session,
    String formattedDate,
  ) async {
    final content = SessionExporter.asPlainText(session);
    final fileName = SessionExporter.suggestedFileName(session, "txt");
    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/$fileName");
    await file.writeAsString(content);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: "text/plain")],
      subject: fileName,
    );
    if (!mounted) return;
    context.showSnackBar(context.l10n.historyExportSharedMessage);
  }

  Future<void> _shareAsMd(
    TranscriptionSession session,
    String formattedDate,
  ) async {
    final content = SessionExporter.asMarkdown(
      session,
      formattedDate: formattedDate,
    );
    final fileName = SessionExporter.suggestedFileName(session, "md");
    final tempDir = await getTemporaryDirectory();
    final file = File("${tempDir.path}/$fileName");
    await file.writeAsString(content);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: "text/markdown")],
      subject: fileName,
    );
    if (!mounted) return;
    context.showSnackBar(context.l10n.historyExportSharedMessage);
  }

  Future<void> _copyMarkdown(
    TranscriptionSession session,
    String formattedDate,
  ) async {
    final content = SessionExporter.asMarkdown(
      session,
      formattedDate: formattedDate,
    );
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    context.showSnackBar(context.l10n.dictationCopiedMessage);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final variant = theme.colorScheme.onSurfaceVariant;
    final session = widget.session;
    final hasRawText = session.rawText.trim() != session.cleanedText.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (session.title != null) ...[
          Text(
            session.title!,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.gapVXs,
        ],
        Text(
          context.formatDateTime(session.createdAt),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight:
                session.title != null ? FontWeight.w400 : FontWeight.w600,
            color: session.title != null ? variant : null,
          ),
        ),
        AppSpacing.gapVXs,
        Text(
          _statsLine(context, session),
          style: theme.textTheme.bodySmall?.copyWith(color: variant),
        ),
        AppSpacing.gapVXl,
        // ── Tags ──────────────────────────────────────────────────────────
        Text(l10n.historyTagsLabel, style: theme.textTheme.labelLarge),
        AppSpacing.gapVSm,
        _TagEditor(
          tags: session.tags,
          controller: _tagController,
          onAdd: _addTag,
          onRemove: _removeTag,
        ),
        AppSpacing.gapVXl,
        // ── Texte ─────────────────────────────────────────────────────────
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
        // ── Post-traitements ──────────────────────────────────────────────
        Text(
          l10n.historyPostTreatmentsTitle,
          style: theme.textTheme.labelLarge,
        ),
        AppSpacing.gapVSm,
        _PostTreatmentSection(session: session),
        AppSpacing.gapVXl,
        FilledButton.icon(
          onPressed: () => _copy(context, session.cleanedText),
          icon: const Icon(Icons.copy_rounded),
          label: Text(l10n.dictationCopyAction),
        ),
        AppSpacing.gapVSm,
        OutlinedButton.icon(
          onPressed: _showExportSheet,
          icon: const Icon(Icons.share_rounded),
          label: Text(l10n.historyExportAction),
        ),
        AppSpacing.gapVSm,
        OutlinedButton.icon(
          onPressed: widget.onDelete,
          style: OutlinedButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: Text(l10n.historyDeleteAction),
        ),
      ],
    );
  }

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

/// Éditeur d'étiquettes : chips existantes + champ d'ajout.
class _TagEditor extends StatelessWidget {
  const _TagEditor({
    required this.tags,
    required this.controller,
    required this.onAdd,
    required this.onRemove,
  });

  final List<String> tags;
  final TextEditingController controller;
  final Future<void> Function(String) onAdd;
  final Future<void> Function(String) onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (tags.isNotEmpty)
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in tags)
                Chip(
                  label: Text(tag),
                  deleteIcon: const Icon(Icons.close_rounded, size: 16),
                  onDeleted: () => onRemove(tag),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        if (tags.isNotEmpty) AppSpacing.gapVSm,
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: l10n.historyAddTagHint,
                  isDense: true,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLow,
                  border: const OutlineInputBorder(
                    borderRadius: AppSpacing.roundedLg,
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: AppSpacing.insetHMd,
                ),
                onSubmitted: onAdd,
                textInputAction: TextInputAction.done,
              ),
            ),
            AppSpacing.gapHSm,
            FilledButton.tonal(
              onPressed: () => onAdd(controller.text),
              child: Text(l10n.historyAddTagAction),
            ),
          ],
        ),
      ],
    );
  }
}

/// Section de post-traitements : chips de sélection, progression et résultat.
class _PostTreatmentSection extends ConsumerWidget {
  const _PostTreatmentSection({required this.session});

  final TranscriptionSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ts = ref.watch(historyTransformProvider(session.uid));
    final isRunning = ts.isRunning;
    final buffer = ts.streamingBuffer;

    final persistedResult = session.lastTransformResult;
    final persistedType = session.lastTransformType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PostTreatmentChips(
          selected: isRunning ? null : persistedType,
          isBusy: isRunning,
          onSelected: (type) => ref
              .read(historyTransformProvider(session.uid).notifier)
              .transform(type),
        ),
        if (isRunning) ...[
          AppSpacing.gapVSm,
          const LinearProgressIndicator(),
          if (buffer != null && buffer.isNotEmpty) ...[
            AppSpacing.gapVSm,
            _TextSurface(child: SelectableText(buffer)),
          ],
        ] else if (persistedResult != null && persistedResult.isNotEmpty) ...[
          AppSpacing.gapVMd,
          if (persistedType != null)
            Text(
              l10n.historyPostTransformResultLabel(
                _transformTypeLabel(persistedType, l10n),
              ),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          AppSpacing.gapVSm,
          _TextSurface(
            child: _TransformDiffText(
              original: session.cleanedText,
              result: persistedResult,
            ),
          ),
          AppSpacing.gapVSm,
          OutlinedButton.icon(
            onPressed: () => _copyResult(context, persistedResult),
            icon: const Icon(Icons.copy_rounded),
            label: Text(l10n.dictationCopyAction),
          ),
        ],
      ],
    );
  }

  Future<void> _copyResult(BuildContext context, String result) async {
    await Clipboard.setData(ClipboardData(text: result));
    if (!context.mounted) return;
    context.showSnackBar(context.l10n.historyTransformCopied);
  }
}

/// Chips de sélection d'un outil de post-traitement.
class _PostTreatmentChips extends StatelessWidget {
  const _PostTreatmentChips({
    required this.selected,
    required this.isBusy,
    required this.onSelected,
  });

  final TransformType? selected;
  final bool isBusy;
  final ValueChanged<TransformType> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final type in TransformType.values.where(
          (t) => t != TransformType.command,
        ))
          ChoiceChip(
            label: Text(_transformTypeLabel(type, l10n)),
            selected: selected == type,
            onSelected: isBusy ? null : (_) => onSelected(type),
          ),
      ],
    );
  }
}

/// Diff mot-à-mot entre le texte original et le résultat du post-traitement.
class _TransformDiffText extends StatelessWidget {
  const _TransformDiffText({required this.original, required this.result});

  final String original;
  final String result;

  @override
  Widget build(BuildContext context) {
    final base = (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .copyWith(height: 1.6);
    final segments = wordDiff(original, result);

    final spans = <InlineSpan>[
      for (var i = 0; i < segments.length; i++)
        TextSpan(
          text: i == segments.length - 1
              ? segments[i].text
              : "${segments[i].text} ",
          style: _styleFor(context, base, segments[i].op),
        ),
    ];

    return SelectableText.rich(TextSpan(children: spans), style: base);
  }

  TextStyle _styleFor(BuildContext context, TextStyle base, DiffOp op) {
    return switch (op) {
      DiffOp.kept => base,
      DiffOp.added => base.copyWith(
        color: context.diffAdded,
        backgroundColor: context.diffAddedSoft,
      ),
      DiffOp.removed => base.copyWith(
        color: context.diffRemoved,
        decoration: TextDecoration.lineThrough,
        decorationColor: context.diffRemoved,
      ),
    };
  }
}

String _transformTypeLabel(TransformType type, AppLocalizations l10n) {
  return switch (type) {
    TransformType.formal => l10n.dictationTransformFormal,
    TransformType.summary => l10n.dictationTransformSummary,
    TransformType.short => l10n.dictationTransformShort,
    TransformType.long => l10n.dictationTransformLong,
    TransformType.bullets => l10n.dictationTransformBullets,
    TransformType.translate => l10n.dictationTransformTranslate,
    TransformType.command => l10n.dictationTransformCommand,
  };
}

/// Feuille modale listant les options d'export d'une session.
class _ExportBottomSheet extends StatelessWidget {
  const _ExportBottomSheet({
    required this.onShareTxt,
    required this.onShareMarkdown,
    required this.onCopyMarkdown,
  });

  final VoidCallback onShareTxt;
  final VoidCallback onShareMarkdown;
  final VoidCallback onCopyMarkdown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppSpacing.insetLg.copyWith(bottom: AppSpacing.sm),
            child: Text(
              l10n.historyExportSheetTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.text_snippet_outlined),
            title: Text(l10n.historyExportShareTxt),
            onTap: onShareTxt,
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined),
            title: Text(l10n.historyExportShareMarkdown),
            onTap: onShareMarkdown,
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.content_paste_rounded),
            title: Text(l10n.historyExportCopyMarkdown),
            onTap: onCopyMarkdown,
          ),
          AppSpacing.gapVSm,
        ],
      ),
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
