import 'package:evostream/components/editable_list.dart';
import 'package:evostream/components/tabbed_page.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/person_repository.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/server/invite_dialog.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = context.data;
    return TabbedPage(
      title: l10n.team,
      tabs: {
        l10n.athletes: _PeopleList(
          people: data.athletes,
          isCoach: false,
          addLabel: l10n.newAthlete,
          emptyTitle: l10n.noAthletes,
        ),
        l10n.coaches: _PeopleList(
          people: data.coaches,
          isCoach: true,
          addLabel: l10n.newCoach,
          emptyTitle: l10n.noCoaches,
        ),
      },
    );
  }
}

class _PeopleList extends StatelessWidget {
  const _PeopleList({
    required this.people,
    required this.isCoach,
    required this.addLabel,
    required this.emptyTitle,
  });

  final PersonRepository people;
  final bool isCoach;
  final String addLabel;
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    return EditableList<Person>(
      items: people.watchAll,
      isArchived: (person) => person.archived,
      addLabel: addLabel,
      onAdd: () async {
        final name = await _askName(context, title: addLabel);
        if (name != null) await people.add(name);
      },
      emptyTitle: emptyTitle,
      itemBuilder: _buildPerson,
    );
  }

  Widget _buildPerson(BuildContext context, Person person) {
    final l10n = AppLocalizations.of(context);

    Future<void> rename() async {
      final name = await _askName(
        context,
        title: l10n.rename,
        initialValue: person.name,
      );
      if (name != null) await people.rename(person.id, name);
    }

    return Tile(
      key: ValueKey(person.id),
      title: person.name,
      leading: Avatar(name: person.name),
      onTap: rename,
      trailing: MoreButton(
        entries: [
          .action(title: l10n.rename, icon: Icons.edit, onSelected: rename),
          if (context.data.sync != null)
            .action(
              title: l10n.invite,
              icon: Icons.qr_code,
              onSelected: () => showInvite(context, person, isCoach: isCoach),
            ),
          .action(
            title: person.archived ? l10n.restore : l10n.archive,
            icon: person.archived ? Icons.unarchive : Icons.archive,
            onSelected: () => people.setArchived(person.id, !person.archived),
          ),
        ],
      ),
    );
  }

  Future<String?> _askName(
    BuildContext context, {
    required String title,
    String? initialValue,
  }) async {
    final l10n = AppLocalizations.of(context);
    final name = await DialogBuilder(title: title).prompt(
      context,
      label: l10n.name,
      initialValue: initialValue,
      textCapitalization: .words,
      validator: FieldValidators.required(),
      confirmLabel: l10n.save,
    );
    return name?.trim();
  }
}
