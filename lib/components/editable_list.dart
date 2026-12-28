import 'package:evostream/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// The stored items of a kind, with a button to add one. The archived ones
/// are in a closed section at the end.
class EditableList<T> extends StatelessWidget {
  const EditableList({
    required this.items,
    required this.itemBuilder,
    required this.addLabel,
    required this.onAdd,
    required this.emptyTitle,
    this.emptyDescription,
    this.isArchived,
    super.key,
  });

  final Stream<List<T>> Function() items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String addLabel;
  final VoidCallback onAdd;
  final String emptyTitle;
  final String? emptyDescription;

  /// Null when the items cannot be archived.
  final bool Function(T item)? isArchived;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: .centerRight,
          child: Button.tonal(
            label: addLabel,
            icon: Icons.add,
            onPressed: onAdd,
          ),
        ).padded(const .all(8)),
        Expanded(
          child: AsyncView<List<T>>.stream(
            stream: items,
            emptyBuilder: (context) => EmptyState(
              title: emptyTitle,
              description: emptyDescription,
            ),
            builder: _buildList,
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, List<T> items) {
    final isArchived = this.isArchived ?? (_) => false;
    final archived = items.where(isArchived).toList();
    return ListView(
      children: [
        for (final item in items)
          if (!isArchived(item)) itemBuilder(context, item),
        if (archived.isNotEmpty)
          CollapsibleSection(
            title: AppLocalizations.of(context).archived,
            initiallyExpanded: false,
            child: Column(
              children: [
                for (final item in archived) itemBuilder(context, item),
              ],
            ),
          ),
      ],
    );
  }
}

/// Opens the actions of a list item.
class MoreButton extends StatelessWidget {
  const MoreButton({required this.entries, this.tone, super.key});

  final List<ContextMenuEntry> entries;

  /// Neutral by default.
  final Tone? tone;

  @override
  Widget build(BuildContext context) {
    return ContextMenu.withAnchor(
      entries: entries,
      anchorBuilder: (context, openMenu) => Button.icon(
        icon: Icons.more_vert,
        tone: tone ?? context.tokens.colors.neutral,
        tooltip: AppLocalizations.of(context).more,
        onPressed: openMenu,
      ),
    );
  }
}
