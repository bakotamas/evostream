import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sorted_by_name.dart';
import 'package:evostream/models/person/person.dart';

/// The athletes or the coaches of the team, whichever [_table] holds.
class PersonRepository<T extends PersonColumns> {
  PersonRepository(this._db, this._table);

  final AppDatabase _db;
  final TableInfo<T, Person> _table;

  /// Everyone, the archived too, by name.
  Stream<List<Person>> watchAll() => _all.watch().map(_sorted);

  Future<List<Person>> getAll() async => _sorted(await _all.get());

  SimpleSelectStatement<T, Person> get _all =>
      _db.select(_table)..where((t) => t.deleted.not());

  List<Person> _sorted(List<Person> people) =>
      people.sortedByName((person) => person.name);

  Future<int> add(String name) {
    return _db
        .into(_table)
        .insert(RawValuesInsertable<Person>({'name': Variable(name)}));
  }

  Future<void> rename(int id, String name) {
    return _db.change(
      _table,
      id,
      RawValuesInsertable<Person>({'name': Variable(name)}),
    );
  }

  Future<void> setArchived(int id, bool archived) {
    return _db.change(
      _table,
      id,
      RawValuesInsertable<Person>({'archived': Variable(archived)}),
    );
  }
}
