import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sorted_by_name.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/trial/trial_result.dart';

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

  /// What the athlete with [uuid] achieved in every session, the latest
  /// first.
  Stream<List<TrialResult>> watchResultsOf(String uuid) =>
      _resultsOf(uuid).watch().asyncMap(_withCrews);

  /// The same in one session.
  Future<List<TrialResult>> resultsIn(int sessionId, String uuid) async {
    final query = _resultsOf(uuid)..where(_db.sessions.id.equals(sessionId));
    return _withCrews(await query.get());
  }

  JoinedSelectStatement _resultsOf(String uuid) {
    final AppDatabase(
      :trialEntries,
      :trialRuns,
      :sessions,
      :trialEntryAthletes,
      :athletes,
    ) = _db;
    return _db.select(trialEntries).join([
        innerJoin(trialRuns, trialRuns.id.equalsExp(trialEntries.runId)),
        innerJoin(
          sessions,
          sessions.id.equalsExp(trialRuns.sessionId),
          useColumns: false,
        ),
        innerJoin(
          trialEntryAthletes,
          trialEntryAthletes.entryId.equalsExp(trialEntries.id),
          useColumns: false,
        ),
        innerJoin(
          athletes,
          athletes.id.equalsExp(trialEntryAthletes.athleteId),
          useColumns: false,
        ),
      ])
      ..where(
        sessions.deleted.not() &
            trialRuns.startedAt.isNotNull() &
            athletes.uuid.equals(uuid),
      )
      ..orderBy([
        OrderingTerm.desc(trialRuns.startedAt),
        OrderingTerm.desc(trialRuns.id),
      ]);
  }

  Future<List<TrialResult>> _withCrews(List<TypedResult> rows) async {
    final entries = [for (final row in rows) row.readTable(_db.trialEntries)];
    final links =
        await (_db.select(_db.trialEntryAthletes).join([
              innerJoin(
                _db.athletes,
                _db.athletes.id.equalsExp(_db.trialEntryAthletes.athleteId),
              ),
            ])..where(
              _db.trialEntryAthletes.entryId.isIn([
                for (final entry in entries) entry.id,
              ]),
            ))
            .get();
    final crews = <int, List<Person>>{};
    for (final link in links) {
      final entryId = link.readTable(_db.trialEntryAthletes).entryId;
      (crews[entryId] ??= []).add(link.readTable(_db.athletes));
    }
    return [
      for (final (index, row) in rows.indexed)
        _result(
          row.readTable(_db.trialRuns),
          entries[index],
          crews[entries[index].id]!,
        ),
    ];
  }

  TrialResult _result(
    TrialRunRow run,
    TrialEntryRow entry,
    List<Person> crew,
  ) {
    final finishMs = entry.finishMs;
    return TrialResult(
      startedAt: run.startedAt!,
      distance: switch (run.distance) {
        final json? => TrialDistance.fromJson(json, id: run.distanceId),
        null => null,
      },
      crew: crew.sortedByName((person) => person.name),
      // An athlete does not get the entries of the others, so the start
      // cannot be added up from those before it, as in a run.
      time: finishMs == null || entry.status != .ok
          ? null
          : Duration(milliseconds: finishMs - entry.offsetMs),
      status: entry.status,
    );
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
