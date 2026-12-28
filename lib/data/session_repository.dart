import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/models/session/workout_session.dart';

class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;

  /// Every session, in no particular order.
  Stream<List<WorkoutSession>> watchAll() {
    // Who takes part is only ever saved along with the session itself, so
    // watching the sessions is enough to notice that too.
    final query = _db.select(_db.sessions)..where((t) => t.deleted.not());
    return query.watch().asyncMap(_withPeople);
  }

  Future<WorkoutSession> find(int id) async {
    final query = _db.select(_db.sessions)..where((t) => t.id.equals(id));
    return (await _withPeople(await query.get())).single;
  }

  Future<List<WorkoutSession>> _withPeople(List<SessionRow> rows) async {
    final ids = [for (final row in rows) row.id];
    final athletes = groupBy(
      await (_db.select(
        _db.sessionAthletes,
      )..where((t) => t.sessionId.isIn(ids))).get(),
      (link) => link.sessionId,
    );
    final coaches = groupBy(
      await (_db.select(
        _db.sessionCoaches,
      )..where((t) => t.sessionId.isIn(ids))).get(),
      (link) => link.sessionId,
    );
    return [
      for (final row in rows)
        WorkoutSession(
          id: row.id,
          workout: row.workout,
          status: row.status,
          plannedAt: row.plannedAt,
          startedAt: row.startedAt,
          finishedAt: row.finishedAt,
          athleteIds: [
            for (final link in athletes[row.id] ?? const []) link.athleteId,
          ],
          coachIds: [
            for (final link in coaches[row.id] ?? const []) link.coachId,
          ],
          note: row.note,
          weather: row.weather,
        ),
    ];
  }

  /// Saves what the coach fills in, and gives the id of the session. How far
  /// a saved session got is up to [start] and [finish].
  Future<int> save(WorkoutSession session) {
    return _db.transaction(() async {
      final details = SessionsCompanion(
        plannedAt: Value(session.plannedAt),
        note: Value(session.note),
        weather: Value(session.weather),
      );
      var id = session.id;
      if (id == null) {
        id = await _db
            .into(_db.sessions)
            .insert(
              details.copyWith(
                workout: Value(session.workout),
                status: Value(session.status),
              ),
            );
      } else {
        await _db.change(_db.sessions, id, details);
      }
      await _savePeople(id, session);
      return id;
    });
  }

  Future<void> _savePeople(int id, WorkoutSession session) async {
    await (_db.delete(
      _db.sessionAthletes,
    )..where((t) => t.sessionId.equals(id))).go();
    await (_db.delete(
      _db.sessionCoaches,
    )..where((t) => t.sessionId.equals(id))).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.sessionAthletes, [
          for (final athleteId in session.athleteIds)
            SessionAthletesCompanion.insert(
              sessionId: id,
              athleteId: athleteId,
            ),
        ])
        ..insertAll(_db.sessionCoaches, [
          for (final coachId in session.coachIds)
            SessionCoachesCompanion.insert(sessionId: id, coachId: coachId),
        ]);
    });
  }

  Future<void> delete(int id) {
    return _db.transaction(() async {
      await _clearProgress(id);
      await _db.change(
        _db.sessions,
        id,
        const SessionsCompanion(deleted: Value(true)),
      );
    });
  }

  Future<void> start(int id) {
    return _db.change(
      _db.sessions,
      id,
      SessionsCompanion(
        status: const Value(SessionStatus.running),
        startedAt: Value(clock.now()),
      ),
    );
  }

  Future<void> finish(int id) {
    return _db.transaction(() async {
      await _clearProgress(id);
      await _db.change(
        _db.sessions,
        id,
        SessionsCompanion(
          status: const Value(SessionStatus.finished),
          finishedAt: Value(clock.now()),
        ),
      );
    });
  }

  /// Where the running session [id] was left, null at its very start.
  Future<WorkoutProgress?> progressOf(int id) async {
    final query = _db.select(_db.sessionProgress)
      ..where((t) => t.sessionId.equals(id));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return WorkoutProgress(
      step: row.step,
      elapsed: Duration(milliseconds: row.elapsedMs),
    );
  }

  Future<void> saveProgress(int id, WorkoutProgress progress) {
    return _db
        .into(_db.sessionProgress)
        .insertOnConflictUpdate(
          SessionProgressCompanion.insert(
            sessionId: Value(id),
            step: progress.step,
            elapsedMs: progress.elapsed.inMilliseconds,
          ),
        );
  }

  Future<void> _clearProgress(int id) {
    return (_db.delete(
      _db.sessionProgress,
    )..where((t) => t.sessionId.equals(id))).go();
  }
}
