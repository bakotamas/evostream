import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';

class TrialRepository {
  TrialRepository(this._db);

  final AppDatabase _db;

  /// The runs of a session, those not started too, in the order they were
  /// made.
  Future<List<TrialRun>> ofSession(int sessionId) async {
    final runs =
        await (_db.select(_db.trialRuns)
              ..where((t) => t.sessionId.equals(sessionId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    final entries =
        await (_db.select(_db.trialEntries)
              ..where((t) => t.runId.isIn([for (final run in runs) run.id]))
              ..orderBy([(t) => OrderingTerm(expression: t.position)]))
            .get();
    final athletes = await (_db.select(
      _db.trialEntryAthletes,
    )..where((t) => t.entryId.isIn([for (final e in entries) e.id]))).get();

    final entriesByRun = groupBy(entries, (entry) => entry.runId);
    final athletesByEntry = groupBy(athletes, (link) => link.entryId);
    return [
      for (final run in runs)
        TrialRun(
          id: run.id,
          partId: run.partId,
          round: run.round,
          distance: switch (run.distance) {
            final json? => TrialDistance.fromJson(json, id: run.distanceId),
            null => null,
          },
          startMode: run.startMode,
          defaultInterval: _duration(run.defaultIntervalMs)!,
          startedAt: run.startedAt,
          entries: [
            for (final entry in entriesByRun[run.id] ?? const <TrialEntryRow>[])
              TrialEntry(
                id: entry.id,
                athleteIds: [
                  for (final link in athletesByEntry[entry.id] ?? const [])
                    link.athleteId,
                ],
                gap: _duration(entry.gapMs),
                finish: _duration(entry.finishMs),
                status: entry.status,
              ),
          ],
        ),
    ];
  }

  Duration? _duration(int? ms) =>
      ms == null ? null : Duration(milliseconds: ms);

  /// Saves [run] as it is when its turn comes, and gives it and its entries
  /// their ids. Saves run one after the other, so none has to be awaited
  /// before the next.
  Future<void> save(int sessionId, TrialRun run) {
    return _db.transaction(() async {
      final runId = await _saveRun(sessionId, run);

      final ids = [for (final entry in run.entries) ?entry.id];
      final stored = _db.selectOnly(_db.trialEntries)
        ..addColumns([_db.trialEntries.id])
        ..where(_db.trialEntries.runId.equals(runId));
      await (_db.delete(
        _db.trialEntryAthletes,
      )..where((t) => t.entryId.isInQuery(stored))).go();
      await (_db.delete(
        _db.trialEntries,
      )..where((t) => t.runId.equals(runId) & t.id.isNotIn(ids))).go();

      final offsets = run.offsets;
      for (final (position, entry) in run.entries.indexed) {
        await _saveEntry(runId, entry, position, offsets[position]);
      }

      // The run is synced as part of its session.
      await _db.change(_db.sessions, sessionId, const SessionsCompanion());
    });
  }

  Future<int> _saveRun(int sessionId, TrialRun run) async {
    final values = TrialRunsCompanion.insert(
      sessionId: sessionId,
      partId: run.partId,
      round: run.round,
      distanceId: Value(run.distance?.id),
      distance: Value(run.distance?.toJson()),
      startMode: run.startMode,
      defaultIntervalMs: Value(run.defaultInterval.inMilliseconds),
      startedAt: Value(run.startedAt),
    );
    final id = run.id;
    if (id == null) {
      return run.id = await _db.into(_db.trialRuns).insert(values);
    }
    await (_db.update(
      _db.trialRuns,
    )..where((t) => t.id.equals(id))).write(values);
    return id;
  }

  Future<void> _saveEntry(
    int runId,
    TrialEntry entry,
    int position,
    Duration offset,
  ) async {
    final values = TrialEntriesCompanion.insert(
      runId: runId,
      position: position,
      gapMs: Value(entry.gap?.inMilliseconds),
      offsetMs: offset.inMilliseconds,
      finishMs: Value(entry.finish?.inMilliseconds),
      status: entry.status,
    );
    var id = entry.id;
    if (id == null) {
      id = entry.id = await _db.into(_db.trialEntries).insert(values);
    } else {
      final entryId = id;
      await (_db.update(
        _db.trialEntries,
      )..where((t) => t.id.equals(entryId))).write(values);
    }
    for (final athleteId in entry.athleteIds) {
      await _db
          .into(_db.trialEntryAthletes)
          .insert(
            TrialEntryAthletesCompanion.insert(
              entryId: id,
              athleteId: athleteId,
            ),
          );
    }
  }
}
