import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sorted_by_name.dart';
import 'package:evostream/models/trial/trial_distance.dart';

class TrialDistanceRepository {
  TrialDistanceRepository(this._db);

  final AppDatabase _db;

  /// Every distance, the archived too, by name.
  Stream<List<TrialDistance>> watchAll() {
    final query = _db.select(_db.trialDistances)..where((t) => t.deleted.not());
    return query.watch().map(
      (distances) => distances.sortedByName((distance) => distance.name),
    );
  }

  Future<void> save(TrialDistance distance) async {
    final values = TrialDistancesCompanion.insert(
      name: distance.name,
      description: distance.description,
      meters: Value(distance.meters),
      archived: Value(distance.archived),
    );
    final id = distance.id;
    if (id == null) {
      await _db.into(_db.trialDistances).insert(values);
    } else {
      await _db.change(_db.trialDistances, id, values);
    }
  }

  Future<void> setArchived(int id, bool archived) {
    return _db.change(
      _db.trialDistances,
      id,
      TrialDistancesCompanion(archived: Value(archived)),
    );
  }
}
