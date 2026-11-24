import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../../../core/extensions/build_context_extension.dart";
import "../../../../core/theme/app_spacing.dart";
import "../../../../shared/presentation/widgets/layouts/app_scaffold.dart";
import "../../../../shared/presentation/widgets/others/index.dart";
import "../../domain/entities/index.dart";
import "../providers/dict_providers.dart";

/// Dictionnaire personnalisé : mots et jargon, groupables en collections.
class DictionaryPage extends ConsumerStatefulWidget {
  const DictionaryPage({super.key});

  @override
  ConsumerState<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends ConsumerState<DictionaryPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    _tabs.dispose();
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

  Future<void> _editCategory(DictEntry entry) async {
    final choice = await showModalBottomSheet<_CategoryChoice>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CategorySheet(
        current: entry.category,
        categories: ref.read(dictCategoriesProvider),
      ),
    );
    if (choice == null || !mounted) return;
    await ref.read(dictProvider.notifier).setCategory(entry, choice.category);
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
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: l10n.dictionaryTabAll),
              Tab(text: l10n.dictionaryTabCollections),
            ],
          ),
          AppSpacing.gapVLg,
          _AddWordRow(controller: _controller, onAdd: _add),
          AppSpacing.gapVLg,
          Expanded(
            child: entries.when(
              data: (list) => list.isEmpty
                  ? const _EmptyView()
                  : TabBarView(
                      controller: _tabs,
                      children: [
                        _AllWordsTab(
                          entries: list,
                          onDelete: _delete,
                          onEdit: _editCategory,
                        ),
                        _CollectionsTab(
                          entries: list,
                          onDelete: _delete,
                          onEdit: _editCategory,
                        ),
                      ],
                    ),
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

class _AllWordsTab extends StatelessWidget {
  const _AllWordsTab({
    required this.entries,
    required this.onDelete,
    required this.onEdit,
  });

  final List<DictEntry> entries;
  final ValueChanged<int> onDelete;
  final ValueChanged<DictEntry> onEdit;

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
          child: _WordTile(entry: entry, onDelete: onDelete, onEdit: onEdit),
        );
      },
    );
  }
}

class _CollectionsTab extends StatelessWidget {
  const _CollectionsTab({
    required this.entries,
    required this.onDelete,
    required this.onEdit,
  });

  final List<DictEntry> entries;
  final ValueChanged<int> onDelete;
  final ValueChanged<DictEntry> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final grouped = _groupByCategory(entries);
    final hasCategories = entries.any(
      (entry) => entry.category != null && entry.category!.isNotEmpty,
    );

    if (!hasCategories) {
      return _CollectionsEmpty(message: l10n.dictionaryCollectionsEmpty);
    }

    final rows = <Widget>[];
    for (final group in grouped) {
      rows.add(_GroupHeader(title: group.title));
      for (final entry in group.entries) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _WordTile(entry: entry, onDelete: onDelete, onEdit: onEdit),
          ),
        );
      }
    }

    return ListView(padding: AppSpacing.insetVXs, children: rows);
  }

  /// Groupe les mots par catégorie (triées), les sans-catégorie en dernier.
  List<_CategoryGroup> _groupByCategory(List<DictEntry> entries) {
    final byCategory = <String, List<DictEntry>>{};
    final uncategorized = <DictEntry>[];

    for (final entry in entries) {
      final category = entry.category;
      if (category == null || category.isEmpty) {
        uncategorized.add(entry);
      } else {
        byCategory.putIfAbsent(category, () => []).add(entry);
      }
    }

    final groups = [
      for (final category in byCategory.keys.toList()..sort())
        _CategoryGroup(title: category, entries: byCategory[category]!),
    ];
    if (uncategorized.isNotEmpty) {
      groups.add(_CategoryGroup(title: null, entries: uncategorized));
    }
    return groups;
  }
}

class _CategoryGroup {
  const _CategoryGroup({required this.title, required this.entries});

  /// Nom de la catégorie, ou `null` pour les mots sans catégorie.
  final String? title;
  final List<DictEntry> entries;
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Text(
        title ?? context.l10n.dictionaryUncategorized,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  const _WordTile({
    required this.entry,
    required this.onDelete,
    required this.onEdit,
  });

  final DictEntry entry;
  final ValueChanged<int> onDelete;
  final ValueChanged<DictEntry> onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = entry.id;
    final category = entry.category;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => onEdit(entry),
        borderRadius: AppSpacing.roundedMd,
        child: Padding(
          padding: AppSpacing.listItemPadding,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      entry.word,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (category != null && category.isNotEmpty) ...[
                      AppSpacing.gapVXs,
                      _CategoryChip(label: category),
                    ],
                  ],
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
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: AppSpacing.chipPadding,
      decoration: BoxDecoration(
        color: selected ? colors.primary : colors.surfaceContainerHighest,
        borderRadius: AppSpacing.roundedFull,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: selected ? colors.onPrimary : colors.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Résultat d'un choix de catégorie dans la feuille.
class _CategoryChoice {
  const _CategoryChoice(this.category);

  /// La catégorie choisie, ou `null` pour « aucune catégorie ».
  final String? category;
}

class _CategorySheet extends StatefulWidget {
  const _CategorySheet({required this.current, required this.categories});

  final String? current;
  final List<String> categories;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _create() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    Navigator.pop(context, _CategoryChoice(value));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: AppSpacing.bottomSheetPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dictionaryCategoryTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            AppSpacing.gapVLg,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _SheetOption(
                  label: l10n.dictionaryCategoryNone,
                  selected: widget.current == null,
                  onTap: () =>
                      Navigator.pop(context, const _CategoryChoice(null)),
                ),
                for (final category in widget.categories)
                  _SheetOption(
                    label: category,
                    selected: category == widget.current,
                    onTap: () =>
                        Navigator.pop(context, _CategoryChoice(category)),
                  ),
              ],
            ),
            AppSpacing.gapVLg,
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _create(),
                    decoration: InputDecoration(
                      hintText: l10n.dictionaryCategoryNewHint,
                    ),
                  ),
                ),
                AppSpacing.gapHMd,
                FilledButton(
                  onPressed: _create,
                  child: Text(l10n.dictionaryCategoryCreate),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.roundedFull,
      child: _CategoryChip(label: label, selected: selected),
    );
  }
}

class _CollectionsEmpty extends StatelessWidget {
  const _CollectionsEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: AppSpacing.insetXl,
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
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
