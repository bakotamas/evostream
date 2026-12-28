import 'package:collection/collection.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/workout/workout.dart';

/// The run number [round] of [block] in a session: the one stored, or a new
/// one with the boats and the gaps of the run before it.
Future<TrialRun> trialRunOf(
  AppData data, {
  required int sessionId,
  required TimeTrialBlock block,
  required int round,
}) async {
  final runs = await data.trials.ofSession(sessionId);
  final stored = runs.firstWhereOrNull(
    (run) => run.partId == block.id && run.round == round,
  );
  if (stored != null && stored.startedAt != null) return stored;

  final started = runs.where((run) => run.startedAt != null);
  // Another block has its own distance and way to start.
  final sameBlock = started.lastWhereOrNull((run) => run.partId == block.id);
  final distanceId = block.distanceId;
  final run =
      stored ??
      TrialRun(
        partId: block.id,
        round: round,
        distance: sameBlock != null
            ? sameBlock.distance
            : distanceId != null
            ? await data.distances.find(distanceId)
            : null,
        startMode: sameBlock?.startMode ?? block.startMode,
        defaultInterval: sameBlock?.defaultInterval ?? block.defaultInterval,
        entries: [
          for (final entry
              in started.lastOrNull?.entries ?? const <TrialEntry>[])
            TrialEntry(athleteIds: entry.athleteIds, gap: entry.gap),
        ],
      );
  return run..setAthletes(await athletesOf(data, sessionId));
}

/// The athletes of a session, by name.
Future<List<int>> athletesOf(AppData data, int sessionId) async {
  final session = await data.sessions.find(sessionId);
  final athletes = await data.athletes.getAll();
  return [
    for (final athlete in athletes)
      if (session.athleteIds.contains(athlete.id)) athlete.id,
  ];
}
