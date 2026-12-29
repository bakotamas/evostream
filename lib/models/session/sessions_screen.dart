import 'package:collection/collection.dart';
import 'package:evostream/components/tabbed_page.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/session/session_details_screen.dart';
import 'package:evostream/models/session/session_screen.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:evostream/models/workout/workout_screen.dart';
import 'package:evostream/models/workout/workout_step.dart';
import 'package:evostream/screens/quick_start_screen.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabbedPage(
      title: l10n.sessions,
      tabs: {
        l10n.list: const _SessionList(),
        l10n.calendar: const _SessionCalendar(),
      },
    );
  }
}

class _SessionList extends StatelessWidget {
  const _SessionList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCoach = context.data.isCoach;
    return Column(
      children: [
        Align(
          alignment: .centerRight,
          child: Wrap(
            alignment: .end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (isCoach)
                Button.tonal(
                  label: l10n.schedule,
                  icon: Icons.event,
                  onPressed: () => _schedule(context),
                ),
              Button(
                label: l10n.quickStart,
                icon: Icons.bolt,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const QuickStartScreen(),
                  ),
                ),
              ),
            ],
          ),
        ).padded(const .all(8)),
        Expanded(
          child: AsyncView.stream(
            stream: context.data.sessions.watchAll,
            emptyBuilder: (context) => EmptyState(
              title: l10n.noSessions,
              description: isCoach
                  ? l10n.noSessionsHint
                  : l10n.noSessionsHintAthlete,
            ),
            builder: _buildList,
          ),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, List<WorkoutSession> sessions) {
    final l10n = AppLocalizations.of(context);
    final byStatus = groupBy(
      sessions.sortedBy((session) => session.date!),
      (session) => session.status,
    );
    final sections = {
      l10n.running: byStatus[SessionStatus.running] ?? [],
      l10n.upcoming: byStatus[SessionStatus.planned] ?? [],
      l10n.past: [...?byStatus[SessionStatus.finished]?.reversed],
    };
    return ListView(
      children: [
        for (final MapEntry(key: title, value: sessions) in sections.entries)
          if (sessions.isNotEmpty) ...[
            _SectionTitle(title),
            for (final session in sessions)
              _SessionTile(session, key: ValueKey(session.id)),
          ],
      ],
    );
  }

  /// Schedules a session of a plan the user picks.
  Future<void> _schedule(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final plans = await context.data.workouts.getAll();
    if (!context.mounted) return;
    if (plans.isEmpty) {
      DialogBuilder(
        title: l10n.noPlans,
        message: l10n.noPlansHint,
      ).alert(context);
      return;
    }
    final plan = await showOptionPicker<Workout>(
      context,
      title: l10n.choosePlan,
      choices: [for (final plan in plans) Choice(plan, plan.name)],
    );
    if (plan != null && context.mounted) await scheduleSession(context, plan);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:colors, :typography) = context.tokens;
    return Text(
      text,
      style: typography.titleSm.c(colors.primary.content),
    ).padded(const .fromLTRB(16, 16, 16, 4));
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile(this.session, {super.key});

  final WorkoutSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final athletes = session.athleteIds.length;
    return Tile(
      title: session.workout.name,
      subtitle: [
        session.date!.formatDateTime(context),
        if (athletes > 0) l10n.athleteCount(athletes),
      ].join(' · '),
      icon: switch (session.status) {
        .planned => Icons.event,
        .running => Icons.timer,
        .finished => Icons.check,
      },
      onTap: () => _open(context, session),
      trailing: session.status == .running && context.data.isCoach
          ? Button.tonal(
              size: .sm,
              label: l10n.continueWorkout,
              selfLoading: true,
              onPressed: () async {
                final route = await sessionWorkoutRoute(
                  context.data,
                  session.id!,
                );
                if (context.mounted) Navigator.of(context).push(route);
              },
            )
          : null,
    );
  }
}

class _SessionCalendar extends StatelessWidget {
  const _SessionCalendar();

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return AsyncView.stream(
      stream: context.data.sessions.watchAll,
      builder: (context, sessions) => SafeArea(
        top: false,
        minimum: const .fromLTRB(8, 8, 8, 0),
        child: CalendarView<WorkoutSession>(
          views: const [.month, .week],
          events: [
            for (final session in sessions)
              CalendarEvent(
                start: session.date!,
                end: _endOf(session),
                title: session.workout.name,
                color: session.status == .finished
                    ? colors.onSurfaceMuted
                    : null,
                data: session,
              ),
          ],
          onEventTap: (event) => _open(context, event.data!),
        ),
      ),
    );
  }

  /// When the session ended, or when it should if it goes by the clock.
  DateTime? _endOf(WorkoutSession session) {
    final finishedAt = session.finishedAt;
    if (finishedAt != null) return finishedAt;
    final duration = totalDuration(session.workout.parts);
    return duration == null ? null : session.date!.add(duration);
  }
}

void _open(BuildContext context, WorkoutSession session) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => context.data.isCoach
          ? SessionScreen(session: session)
          : SessionDetailsScreen(session: session),
    ),
  );
}
