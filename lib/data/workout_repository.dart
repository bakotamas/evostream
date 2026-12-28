import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sorted_by_name.dart';
import 'package:evostream/models/workout/workout.dart';

/// The saved plans.
class WorkoutRepository {
  WorkoutRepository(this._db);

  final AppDatabase _db;

  /// Every plan, by name.
  Stream<List<Workout>> watchAll() => _all.watch().map(_sorted);

  Future<List<Workout>> getAll() async => _sorted(await _all.get());

  SimpleSelectStatement<$WorkoutsTable, Workout> get _all =>
      _db.select(_db.workouts)..where((t) => t.deleted.not());

  List<Workout> _sorted(List<Workout> workouts) =>
      workouts.sortedByName((workout) => workout.name);

  Future<void> save(Workout workout) async {
    final values = WorkoutsCompanion.insert(
      name: workout.name,
      parts: workout.parts,
    );
    final id = workout.id;
    if (id == null) {
      await _db.into(_db.workouts).insert(values);
    } else {
      await _db.change(_db.workouts, id, values);
    }
  }

  Future<void> delete(int id) {
    return _db.change(
      _db.workouts,
      id,
      const WorkoutsCompanion(deleted: Value(true)),
    );
  }
}
