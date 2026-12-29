import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/session/weather.dart';
import 'package:evostream/models/session/workout_session.dart';
import 'package:evostream/models/trial/trial.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:evostream/models/workout/workout.dart';
import 'package:uuid/uuid.dart';

part 'database.g.dart';

final partsConverter = TypeConverter.json2<List<WorkoutPart>>(
  fromJson: partsFromJson,
  toJson: (parts) => [for (final part in parts) part.toJson()],
);

final workoutConverter = TypeConverter.json2<Workout>(
  fromJson: (json) => Workout.fromJson(json! as Map<String, dynamic>),
  toJson: (workout) => workout.toJson(),
);

final weatherConverter = TypeConverter.json2<Weather>(
  fromJson: (json) => Weather.fromJson(json! as Map<String, dynamic>),
  toJson: (weather) => weather.toJson(),
);

final jsonConverter = TypeConverter.json2<Map<String, dynamic>>(
  fromJson: (json) => json! as Map<String, dynamic>,
  toJson: (json) => json,
);

/// Milliseconds since the epoch: sorts as it is, and is the same everywhere.
class TimeConverter extends TypeConverter<DateTime, int> {
  const TimeConverter();

  @override
  DateTime fromSql(int fromDb) => DateTime.fromMillisecondsSinceEpoch(fromDb);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// The columns of a table that is synced with the server.
mixin SyncColumns on Table {
  late final id = integer().autoIncrement()();

  /// Tells the row apart from those made on other devices. Only the sync
  /// uses it.
  late final uuid = text().unique().clientDefault(() => const Uuid().v4())();

  /// The revision the server gave the row, null until it is uploaded.
  late final rev = integer().nullable()();

  /// Whether the row waits to be uploaded.
  late final dirty = boolean().withDefault(const Constant(true))();

  /// Goes up with each change, to notice one made during an upload.
  late final version = integer().withDefault(const Constant(1))();

  /// The row as the server last had it, in JSON, to merge conflicts.
  late final base = text().nullable()();

  /// Deleted rows stay, so that the deletion can be synced.
  late final deleted = boolean().withDefault(const Constant(false))();
}

mixin PersonColumns on SyncColumns {
  late final name = text()();
  late final archived = boolean().withDefault(const Constant(false))();
}

@UseRowClass(Person)
class Athletes extends Table with SyncColumns, PersonColumns {}

@UseRowClass(Person)
class Coaches extends Table with SyncColumns, PersonColumns {}

@UseRowClass(TrialDistance)
class TrialDistances extends Table with SyncColumns {
  late final name = text()();
  late final description = text()();
  late final meters = integer().nullable()();
  late final archived = boolean().withDefault(const Constant(false))();
}

@UseRowClass(Workout)
class Workouts extends Table with SyncColumns {
  late final name = text()();
  late final parts = text().map(partsConverter)();
}

@DataClassName('SessionRow')
class Sessions extends Table with SyncColumns {
  late final workout = text().map(workoutConverter)();
  late final status = textEnum<SessionStatus>()();
  late final plannedAt = integer().map(const TimeConverter()).nullable()();
  late final startedAt = integer().map(const TimeConverter()).nullable()();
  late final finishedAt = integer().map(const TimeConverter()).nullable()();
  late final note = text()();
  late final weather = text().map(weatherConverter).nullable()();
}

class SessionAthletes extends Table {
  late final sessionId = integer().references(Sessions, #id)();
  late final athleteId = integer().references(Athletes, #id)();

  @override
  Set<Column> get primaryKey => {sessionId, athleteId};
}

@DataClassName('SessionCoach')
class SessionCoaches extends Table {
  late final sessionId = integer().references(Sessions, #id)();
  late final coachId = integer().references(Coaches, #id)();

  @override
  Set<Column> get primaryKey => {sessionId, coachId};
}

/// Where a running session can go on from. Stays on this device, so saving it
/// every few seconds does not count as a change to the session.
@DataClassName('ProgressRow')
class SessionProgress extends Table {
  late final sessionId = integer().references(Sessions, #id)();
  late final step = integer()();
  late final elapsedMs = integer()();

  @override
  Set<Column> get primaryKey => {sessionId};
}

/// A run of a time trial block. Synced as part of its session, like the
/// tables below it.
@DataClassName('TrialRunRow')
class TrialRuns extends Table {
  late final id = integer().autoIncrement()();
  late final uuid = text().unique().clientDefault(() => const Uuid().v4())();
  late final sessionId = integer().references(Sessions, #id)();
  late final partId = integer()();
  late final round = integer()();
  late final distanceId = integer().nullable().references(
    TrialDistances,
    #id,
  )();

  /// A copy of the distance, in JSON.
  late final distance = text().map(jsonConverter).nullable()();
  late final startMode = textEnum<TrialStartMode>()();
  late final defaultIntervalMs = integer().nullable()();
  late final startedAt = integer().map(const TimeConverter()).nullable()();
}

@DataClassName('TrialEntryRow')
class TrialEntries extends Table {
  late final id = integer().autoIncrement()();
  late final uuid = text().unique().clientDefault(() => const Uuid().v4())();
  late final runId = integer().references(TrialRuns, #id)();
  late final position = integer()();
  late final gapMs = integer().nullable()();
  late final offsetMs = integer()();
  late final finishMs = integer().nullable()();
  late final status = textEnum<TrialEntryStatus>()();
}

class TrialEntryAthletes extends Table {
  late final entryId = integer().references(TrialEntries, #id)();
  late final athleteId = integer().references(Athletes, #id)();

  @override
  Set<Column> get primaryKey => {entryId, athleteId};
}

/// The team server the database is synced with. No row without one.
@DataClassName('ConnectionRow')
class Connections extends Table {
  late final id = integer().autoIncrement()();
  late final server = text()();

  /// The account the server gave at the login, in JSON.
  late final user = text().map(jsonConverter)();

  /// The last revision downloaded.
  late final rev = integer().withDefault(const Constant(0))();
}

@DriftDatabase(
  tables: [
    Athletes,
    Coaches,
    TrialDistances,
    Workouts,
    Sessions,
    SessionAthletes,
    SessionCoaches,
    SessionProgress,
    TrialRuns,
    TrialEntries,
    TrialEntryAthletes,
    Connections,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'evostream'));

  /// Keeps the data of a team apart from what is in the default database.
  AppDatabase.team() : super(driftDatabase(name: 'evostream_team'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(connections);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Writes [values] to a synced row and queues it for upload. Every change
  /// of such a row goes through here.
  ///
  /// Changing a row brings it back if it was deleted on another device
  /// meanwhile, so that nothing made here gets lost.
  Future<void> change<T extends SyncColumns, D>(
    TableInfo<T, D> table,
    int id,
    Insertable<D> values,
  ) {
    return transaction(() async {
      await customUpdate(
        'UPDATE ${table.actualTableName} '
        'SET deleted = 0, dirty = 1, version = version + 1 WHERE id = ?',
        variables: [Variable(id)],
        updates: {table},
        updateKind: .update,
      );
      await (update(table)..where((t) => t.id.equals(id))).write(values);
    });
  }

  /// Deletes everything, for good.
  Future<void> wipe() {
    return transaction(() async {
      // Each table only refers to the ones before it.
      for (final table in allTables.toList().reversed) {
        await delete(table).go();
      }
    });
  }
}
