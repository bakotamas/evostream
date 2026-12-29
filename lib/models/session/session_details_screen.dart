import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/session/weather_label.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_label.dart';
import 'package:evostream/models/trial/trial_result.dart';
import 'package:evostream/models/workout/workout_outline.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// A session as an athlete sees it: only to read, with their own results.
class SessionDetailsScreen extends StatelessWidget {
  const SessionDetailsScreen({required this.session, super.key});

  final WorkoutSession session;

  Future<
    ({
      List<Person> athletes,
      List<Person> coaches,
      List<TrialDistance> distances,
      List<TrialResult> results,
    })
  >
  _load(AppData data) async => (
    athletes: await data.athletes.getAll(),
    coaches: await data.coaches.getAll(),
    distances: await data.distances.getAll(),
    results: await data.trials.resultsIn(
      session.id!,
      data.sync!.user.profileId,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography) = context.tokens;
    final WorkoutSession(:workout, :finishedAt, :note, :weather) = session;
    final data = context.data;

    Widget section(String title, Widget child) {
      return Column(
        crossAxisAlignment: .stretch,
        spacing: 4,
        children: [
          Text(title, style: typography.titleSm.c(colors.primary.content)),
          child,
        ],
      );
    }

    Widget text(String text) =>
        Text(text, style: typography.md.c(colors.onSurface));

    Widget? people(String title, List<Person> people, List<int> ids) {
      final names = [
        for (final person in people)
          if (ids.contains(person.id)) person.name,
      ];
      return names.isEmpty ? null : section(title, text(names.join(', ')));
    }

    return Scaffold(
      body: AppPage.fixed(
        title: workout.name,
        body: SafeArea(
          top: false,
          child: AsyncView(
            load: () => _load(data),
            builder: (context, loaded) => Align(
              alignment: .topCenter,
              child: SingleChildScrollView(
                padding: const .all(16),
                child: Column(
                  crossAxisAlignment: .stretch,
                  spacing: 16,
                  children: [
                    Text(
                      [
                        session.date!.formatDateTime(context),
                        ?finishedAt?.formatDateTime(context),
                      ].join(' – '),
                      style: typography.md.c(colors.onSurfaceMuted),
                    ),
                    if (loaded.results.isNotEmpty)
                      section(
                        l10n.ownResults,
                        Column(
                          children: [
                            // In the order they were made.
                            for (final result in loaded.results.reversed)
                              _ResultRow(result),
                          ],
                        ),
                      ),
                    if (note.isNotEmpty) section(l10n.note, text(note)),
                    ?people(l10n.athletes, loaded.athletes, session.athleteIds),
                    ?people(l10n.coaches, loaded.coaches, session.coachIds),
                    if (weather != null)
                      section(l10n.weather, text(weather.label(l10n))),
                    section(
                      l10n.workout,
                      WorkoutOutline(
                        parts: workout.parts,
                        distances: {
                          for (final distance in loaded.distances)
                            distance.id!: distance,
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.result);

  final TrialResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:colors, :typography) = context.tokens;
    return Tile(
      title: result.distance?.label ?? l10n.timeTrial,
      subtitle: result.crew.length > 1 ? result.crewLabel : null,
      maxTitleLines: 2,
      maxSubtitleLines: 2,
      padding: const .symmetric(vertical: 8),
      trailing: Text(
        result.label(l10n),
        style: typography.md.bold.tabularFigures.c(
          result.time == null ? colors.onSurfaceMuted : colors.onSurface,
        ),
      ),
    );
  }
}
