import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sorted_by_name.dart';
import 'package:evostream/models/trial/trial_distance.dart';

class TrialDistanceRepository {
  TrialDistanceRepository(this._db);

  final AppDatabase _db;

  /// Every distance, the archived too, by name.
  Stream<List<TrialDistance>> watchAll() => _all.watch().map(_sorted);

  Future<List<TrialDistance>> getAll() async => _sorted(await _all.get());

  SimpleSelectStatement<$TrialDistancesTable, TrialDistance> get _all =>
      _db.select(_db.trialDistances)..where((t) => t.deleted.not());

  List<TrialDistance> _sorted(List<TrialDistance> distances) =>
      distances.sortedByName((distance) => distance.name);

  Future<TrialDistance> find(int id) {
    final query = _db.select(_db.trialDistances)..where((t) => t.id.equals(id));
    return query.getSingle();
  }

  /// Gives the id of the distance.
  Future<int> save(TrialDistance distance) async {
    final values = TrialDistancesCompanion.insert(
      name: distance.name,
      description: distance.description,
      meters: Value(distance.meters),
      archived: Value(distance.archived),
    );
    final id = distance.id;
    if (id == null) return _db.into(_db.trialDistances).insert(values);
    await _db.change(_db.trialDistances, id, values);
    return id;
  }

  Future<void> setArchived(int id, bool archived) {
    return _db.change(
      _db.trialDistances,
      id,
      TrialDistancesCompanion(archived: Value(archived)),
    );
  }
}
