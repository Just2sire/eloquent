import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../../shared/presentation/widgets/others/index.dart";
import "../../domain/entities/index.dart";
import "../providers/dict_providers.dart";

/// Dictionnaire personnalisé : mots et jargon qui aident la reconnaissance.
class DictionaryPage extends ConsumerStatefulWidget {
  const DictionaryPage({super.key});

  @override
  ConsumerState<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends ConsumerState<DictionaryPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final word = _controller.text.trim();
    if (word.isEmpty) return;
    ref.read(dictProvider.notifier).add(word);
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _delete(int id) async {
    await ref.read(dictProvider.notifier).delete(id);
    if (!mounted) return;
    context.showSnackBar(context.l10n.dictionaryDeletedMessage);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = ref.watch(dictProvider);

    return AppScaffold(
      appBar: AppBar(title: Text(l10n.navDictionary)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.dictionarySubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          AppSpacing.gapVLg,
          _AddWordRow(controller: _controller, onAdd: _add),
          AppSpacing.gapVLg,
          Expanded(
            child: entries.when(
              data: (list) => list.isEmpty
                  ? const _EmptyView()
                  : _WordList(entries: list, onDelete: _delete),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  _ErrorView(onRetry: () => ref.invalidate(dictProvider)),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddWordRow extends StatelessWidget {
  const _AddWordRow({required this.controller, required this.onAdd});

  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onAdd(),
            decoration: InputDecoration(hintText: l10n.dictionaryAddHint),
          ),
        ),
        AppSpacing.gapHMd,
        _AddButton(onPressed: onAdd, label: l10n.dictionaryAddAction),
      ],
    );
  }
}

/// Bouton rond d'ajout, repris de l'allure des maquettes.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: colors.primary,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: AppSpacing.inputHeight,
            height: AppSpacing.inputHeight,
            child: Icon(Icons.add_rounded, color: colors.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _WordList extends StatelessWidget {
  const _WordList({required this.entries, required this.onDelete});

  final List<DictEntry> entries;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: AppSpacing.insetVXs,
      itemCount: entries.length,
      separatorBuilder: (context, index) => AppSpacing.gapVSm,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return AppFadeSlideIn(
          delay: kStaggerInterval * (index.clamp(0, 8)),
          child: _WordTile(entry: entry, onDelete: onDelete),
        );
      },
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({required this.entry, required this.onDelete});

  final DictEntry entry;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = entry.id;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.listItemPadding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.word,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              onPressed: id == null ? null : () => onDelete(id),
              icon: const Icon(Icons.delete_outline_rounded),
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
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
            Icons.menu_book_rounded,
            size: AppSpacing.iconXxxl,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          AppSpacing.gapVXl,
          Text(
            l10n.dictionaryEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          AppSpacing.gapVSm,
          Text(
            l10n.dictionaryEmptyBody,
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
            l10n.dictionaryErrorBody,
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
