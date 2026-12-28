import 'package:evostream/components/editable_list.dart';
import 'package:evostream/components/tabbed_page.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/session/session_screen.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/distance_screen.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_editor_screen.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabbedPage(
      title: l10n.plans,
      tabs: {
        l10n.plans: const _PlanList(),
        l10n.distances: const _DistanceList(),
      },
    );
  }
}

class _PlanList extends StatelessWidget {
  const _PlanList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditableList<Workout>(
      items: context.data.workouts.watchAll,
      addLabel: l10n.newPlan,
      onAdd: () => _push(context, const WorkoutEditorWidget()),
      emptyTitle: l10n.noPlans,
      emptyDescription: l10n.noPlansHint,
      itemBuilder: _buildPlan,
    );
  }

  Widget _buildPlan(BuildContext context, Workout plan) {
    final l10n = AppLocalizations.of(context);
    final workouts = context.data.workouts;

    void start() => _push(
      context,
      SessionScreen(session: WorkoutSession(workout: plan)),
    );
    void edit() => _push(context, WorkoutEditorWidget(plan: plan));

    return Tile(
      key: ValueKey(plan.id),
      title: plan.name,
      subtitle: totalDuration(plan.parts)?.toClockString(showZeroHours: false),
      onTap: edit,
      trailing: Row(
        mainAxisSize: .min,
        children: [
          Button.icon(
            icon: Icons.play_arrow,
            tooltip: l10n.start,
            onPressed: start,
          ),
          MoreButton(
            entries: [
              .action(
                title: l10n.start,
                icon: Icons.play_arrow,
                onSelected: start,
              ),
              .action(
                title: l10n.schedule,
                icon: Icons.event,
                onSelected: () => scheduleSession(context, plan),
              ),
              .action(title: l10n.edit, icon: Icons.edit, onSelected: edit),
              .action(
                title: l10n.copy,
                icon: Icons.copy,
                onSelected: () => workouts.save(
                  Workout(name: l10n.copyOf(plan.name), parts: plan.parts),
                ),
              ),
              .action(
                title: l10n.delete,
                icon: Icons.delete,
                tone: context.tokens.colors.error,
                onSelected: () async {
                  final sure = await DialogBuilder(
                    title: l10n.deletePlan,
                    message: l10n.deletePlanMessage,
                    tone: context.tokens.colors.error,
                  ).confirm(context, confirmLabel: l10n.delete);
                  if (sure) await workouts.delete(plan.id!);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DistanceList extends StatelessWidget {
  const _DistanceList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EditableList<TrialDistance>(
      items: context.data.distances.watchAll,
      isArchived: (distance) => distance.archived,
      addLabel: l10n.newDistance,
      onAdd: () => _push(context, const DistanceScreen()),
      emptyTitle: l10n.noDistances,
      itemBuilder: _buildDistance,
    );
  }

  Widget _buildDistance(BuildContext context, TrialDistance distance) {
    final l10n = AppLocalizations.of(context);
    final TrialDistance(:meters, :description, :archived) = distance;

    void edit() => _push(context, DistanceScreen(distance: distance));

    return Tile(
      key: ValueKey(distance.id),
      title: distance.name,
      subtitle: [
        if (meters != null) '$meters m',
        if (description.isNotEmpty) description,
      ].join(' · ').nullIfEmpty,
      onTap: edit,
      trailing: MoreButton(
        entries: [
          .action(title: l10n.edit, icon: Icons.edit, onSelected: edit),
          .action(
            title: archived ? l10n.restore : l10n.archive,
            icon: archived ? Icons.unarchive : Icons.archive,
            onSelected: () {
              context.data.distances.setArchived(distance.id!, !archived);
            },
          ),
        ],
      ),
    );
  }
}

void _push(BuildContext context, Widget page) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => page),
  );
}
