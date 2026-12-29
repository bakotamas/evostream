import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/sync/merge.dart';
import 'package:evostream/data/sync/sync_record.dart';

typedef _Json = Map<String, dynamic>;

/// The database as the sync sees it. Works on the stored values themselves,
/// so that nothing it does not know about gets lost.
class SyncStore {
  SyncStore(this._db);

  final AppDatabase _db;

  /// Each table only refers to the ones before it.
  late final List<TableInfo> _tables = [
    _db.athletes,
    _db.coaches,
    _db.trialDistances,
    _db.workouts,
    _db.sessions,
  ];

  /// How many records are in a request.
  static const pageSize = 100;

  /// Comes after every change of a record, those made by the sync too.
  Stream<void> get changes =>
      _db.tableUpdates(TableUpdateQuery.onAllTables(_tables));

  Future<int> countPending() async {
    final counts = [
      for (final table in _tables)
        '(SELECT COUNT(*) FROM ${table.actualTableName} WHERE dirty = 1)',
    ];
    final row = await _db
        .customSelect('SELECT ${counts.join(' + ')} AS n')
        .getSingle();
    return row.read<int>('n');
  }

  /// Whether there is anything the user made.
  Future<bool> get isEmpty async => (await exportAll()).isEmpty;

  Future<int> get rev async =>
      (await _db.select(_db.connections).getSingle()).rev;

  Future<List<PendingRecord>> pending() => _read('dirty = 1');

  /// Everything that is not deleted.
  Future<List<SyncRecord>> exportAll() async {
    return [for (final row in await _read('deleted = 0')) row.record];
  }

  Future<String> uuidOfPerson(int id, {required bool isCoach}) async {
    final rows = await _rows(_people(isCoach), 'id = ?', [id]);
    return rows.single['uuid'] as String;
  }

  Future<String> nameOfPerson(String uuid, {required bool isCoach}) async {
    final rows = await _rows(_people(isCoach), 'uuid = ?', [uuid]);
    return rows.firstOrNull?['name'] as String? ?? '';
  }

  String _people(bool isCoach) =>
      isCoach ? _db.coaches.actualTableName : _db.athletes.actualTableName;

  Future<List<PendingRecord>> _read(String where) {
    return _db.transaction(() async {
      final links = await _Links.load(_db);
      return [
        for (final table in _tables)
          for (final row in await _rows(table.actualTableName, where))
            PendingRecord(
              id: row['id'] as int,
              version: row['version'] as int,
              record: SyncRecord(
                type: table.actualTableName,
                uuid: row['uuid'] as String,
                rev: row['rev'] as int?,
                data: await _dataOf(table, row, links),
              ),
            ),
      ];
    });
  }

  Future<List<_Json>> _rows(
    String table,
    String where, [
    List<Object?> values = const [],
  ]) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM $table WHERE $where ORDER BY id',
          variables: [for (final value in values) Variable(value)],
        )
        .get();
    return [for (final row in rows) row.data];
  }

  /// Marks what was sent as uploaded, unless it was changed since.
  Future<void> markUploaded(PendingRecord sent, int? rev) async {
    final data = sent.record.data;
    await _db.customUpdate(
      'UPDATE ${sent.record.type} '
      'SET rev = ?, base = ?, dirty = (version <> ?) WHERE id = ?',
      variables: [
        Variable(rev),
        Variable(data == null ? null : jsonEncode(data)),
        Variable(sent.version),
        Variable(sent.id),
      ],
      updates: {_tableOf(sent.record.type)!},
      updateKind: .update,
    );
  }

  /// Saves everything downloaded, up to the revision [rev]. Together, for a
  /// record may refer to one that comes after it.
  Future<void> applyAll(List<SyncRecord> records, int rev) {
    return _db.transaction(() async {
      final byType = groupBy(records, (record) => record.type);
      for (final table in _tables) {
        final links = await _Links.load(_db);
        for (final record in byType[table.actualTableName] ?? const []) {
          await _apply(table, record as SyncRecord, links);
        }
      }
      await _db
          .update(_db.connections)
          .write(ConnectionsCompanion(rev: Value(rev)));
    });
  }

  Future<void> _apply(TableInfo table, SyncRecord record, _Links links) async {
    final rows = await _rows(table.actualTableName, 'uuid = ?', [record.uuid]);
    final row = rows.singleOrNull;
    final theirs = record.data;
    if (row == null) {
      if (theirs != null) {
        await _write(table, null, theirs, record, links, dirty: false);
      }
      return;
    }
    // It was uploaded from here.
    if (row['rev'] == record.rev) return;

    var merged = theirs;
    if (row['dirty'] == 1) {
      final base = row['base'] as String?;
      merged = mergeRecords(
        base: base == null ? null : jsonDecode(base) as _Json,
        mine: await _dataOf(table, row, links),
        theirs: theirs,
      );
    }
    await _write(
      table,
      row['id'] as int,
      merged,
      record,
      links,
      dirty: !sameData(merged, theirs),
    );
  }

  TableInfo? _tableOf(String type) =>
      _tables.firstWhereOrNull((table) => table.actualTableName == type);

  Future<_Json?> _dataOf(TableInfo table, _Json row, _Links links) async {
    if (row['deleted'] == 1) return null;
    if (table == _db.trialDistances) {
      return {
        'name': row['name'],
        'description': row['description'],
        'meters': row['meters'],
        'archived': row['archived'] == 1,
      };
    }
    if (table == _db.workouts) {
      return {
        'name': row['name'],
        'parts': _withDistances(
          jsonDecode(row['parts'] as String) as List,
          (id) => links.distances[id],
        ),
      };
    }
    if (table == _db.sessions) return _sessionData(row, links);
    return {'name': row['name'], 'archived': row['archived'] == 1};
  }

  Future<_Json> _sessionData(_Json row, _Links links) async {
    final id = row['id'] as int;
    final workout = jsonDecode(row['workout'] as String) as _Json;
    final weather = row['weather'] as String?;
    final athletes = await (_db.select(
      _db.sessionAthletes,
    )..where((t) => t.sessionId.equals(id))).get();
    final coaches = await (_db.select(
      _db.sessionCoaches,
    )..where((t) => t.sessionId.equals(id))).get();
    return {
      'workout': {
        ...workout,
        'parts': _withDistances(
          workout['parts'] as List,
          (id) => links.distances[id],
        ),
      },
      'status': row['status'],
      'plannedAt': row['planned_at'],
      'startedAt': row['started_at'],
      'finishedAt': row['finished_at'],
      'note': row['note'],
      'weather': weather == null ? null : jsonDecode(weather),
      'athleteIds': [
        for (final link in athletes) links.athletes[link.athleteId]!,
      ]..sort(),
      'coachIds': [for (final link in coaches) links.coaches[link.coachId]!]
        ..sort(),
      'runs': [
        for (final run in await _rows('trial_runs', 'session_id = ?', [id]))
          {
            'uuid': run['uuid'],
            'partId': run['part_id'],
            'round': run['round'],
            'distanceId': links.distances[run['distance_id']],
            'distance': switch (run['distance']) {
              final String distance => jsonDecode(distance),
              _ => null,
            },
            'startMode': run['start_mode'],
            'defaultIntervalMs': run['default_interval_ms'],
            'startedAt': run['started_at'],
            'entries': await _entriesOf(run['id'] as int, links),
          },
      ],
    };
  }

  Future<List<_Json>> _entriesOf(int runId, _Links links) async {
    final entries = await _rows('trial_entries', 'run_id = ?', [runId]);
    return [
      for (final entry in entries.sortedBy((e) => e['position'] as int))
        {
          'uuid': entry['uuid'],
          'position': entry['position'],
          'athleteIds': [
            for (final link in await (_db.select(
              _db.trialEntryAthletes,
            )..where((t) => t.entryId.equals(entry['id'] as int))).get())
              links.athletes[link.athleteId]!,
          ]..sort(),
          'gapMs': entry['gap_ms'],
          'offsetMs': entry['offset_ms'],
          'finishMs': entry['finish_ms'],
          'status': entry['status'],
        },
    ];
  }

  /// Writes [data] to the row with [id], or to a new one. It is what the
  /// server has in [record], merged with what is not uploaded yet.
  Future<void> _write(
    TableInfo table,
    int? id,
    _Json? data,
    SyncRecord record,
    _Links links, {
    required bool dirty,
  }) async {
    final columns = <String, Object?>{
      'uuid': record.uuid,
      'rev': record.rev,
      'base': record.data == null ? null : jsonEncode(record.data),
      'dirty': dirty ? 1 : 0,
      'deleted': data == null ? 1 : 0,
      if (data != null) ..._columnsOf(table, data, links),
    };
    final rowId = await _save(table, id, columns);
    if (data != null && table == _db.sessions) {
      await _writeSessionParts(rowId, data, links);
    }
  }

  _Json _columnsOf(TableInfo table, _Json data, _Links links) {
    if (table == _db.workouts) {
      return {
        'name': data['name'],
        'parts': jsonEncode(
          _withDistances(data['parts'] as List, links.distanceId),
        ),
      };
    }
    if (table == _db.sessions) {
      final workout = data['workout'] as _Json;
      final weather = data['weather'];
      return {
        'workout': jsonEncode({
          ...workout,
          'parts': _withDistances(workout['parts'] as List, links.distanceId),
        }),
        'status': data['status'],
        'planned_at': data['plannedAt'],
        'started_at': data['startedAt'],
        'finished_at': data['finishedAt'],
        'note': data['note'],
        'weather': weather == null ? null : jsonEncode(weather),
      };
    }
    return {
      'name': data['name'],
      'archived': data['archived'] == true ? 1 : 0,
      if (table == _db.trialDistances) ...{
        'description': data['description'],
        'meters': data['meters'],
      },
    };
  }

  /// The runs and entries that are here already keep their ids, as one may be
  /// open on the screen.
  Future<void> _writeSessionParts(int id, _Json data, _Links links) async {
    await (_db.delete(
      _db.sessionAthletes,
    )..where((t) => t.sessionId.equals(id))).go();
    await (_db.delete(
      _db.sessionCoaches,
    )..where((t) => t.sessionId.equals(id))).go();
    await _db.batch((batch) {
      batch
        ..insertAll(_db.sessionAthletes, [
          for (final uuid in data['athleteIds'] as List)
            if (links.athleteId(uuid) case final athleteId?)
              SessionAthletesCompanion.insert(
                sessionId: id,
                athleteId: athleteId,
              ),
        ])
        ..insertAll(_db.sessionCoaches, [
          for (final uuid in data['coachIds'] as List)
            if (links.coachId(uuid) case final coachId?)
              SessionCoachesCompanion.insert(sessionId: id, coachId: coachId),
        ]);
    });

    final runIds = {
      for (final run in await _rows('trial_runs', 'session_id = ?', [id]))
        run['uuid']: run['id'] as int,
    };
    for (final run in (data['runs'] as List).cast<_Json>()) {
      final distance = run['distance'];
      final runId = await _save(_db.trialRuns, runIds.remove(run['uuid']), {
        'uuid': run['uuid'],
        'session_id': id,
        'part_id': run['partId'],
        'round': run['round'],
        'distance_id': links.distanceId(run['distanceId']),
        'distance': distance == null ? null : jsonEncode(distance),
        'start_mode': run['startMode'],
        'default_interval_ms': run['defaultIntervalMs'],
        'started_at': run['startedAt'],
      });
      await _writeEntries(runId, run['entries'] as List, links);
    }
    for (final runId in runIds.values) {
      await _writeEntries(runId, const [], links);
      await (_db.delete(_db.trialRuns)..where((t) => t.id.equals(runId))).go();
    }
  }

  Future<void> _writeEntries(int runId, List entries, _Links links) async {
    final entryIds = {
      for (final entry in await _rows('trial_entries', 'run_id = ?', [runId]))
        entry['uuid']: entry['id'] as int,
    };
    for (final id in entryIds.values) {
      await (_db.delete(
        _db.trialEntryAthletes,
      )..where((t) => t.entryId.equals(id))).go();
    }
    for (final entry in entries.cast<_Json>()) {
      final id = await _save(
        _db.trialEntries,
        entryIds.remove(entry['uuid']),
        {
          'uuid': entry['uuid'],
          'run_id': runId,
          'position': entry['position'],
          'gap_ms': entry['gapMs'],
          'offset_ms': entry['offsetMs'],
          'finish_ms': entry['finishMs'],
          'status': entry['status'],
        },
      );
      for (final uuid in entry['athleteIds'] as List) {
        if (links.athleteId(uuid) case final athleteId?) {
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
    for (final id in entryIds.values) {
      await (_db.delete(_db.trialEntries)..where((t) => t.id.equals(id))).go();
    }
  }

  /// Gives the id of the row.
  Future<int> _save(TableInfo table, int? id, _Json columns) async {
    final names = columns.keys;
    final variables = [for (final value in columns.values) Variable(value)];
    if (id == null) {
      return _db.customInsert(
        'INSERT INTO ${table.actualTableName} (${names.join(', ')}) '
        'VALUES (${names.map((_) => '?').join(', ')})',
        variables: variables,
        updates: {table},
      );
    }
    await _db.customUpdate(
      'UPDATE ${table.actualTableName} '
      'SET ${names.map((name) => '$name = ?').join(', ')} WHERE id = ?',
      variables: [...variables, Variable(id)],
      updates: {table},
      updateKind: .update,
    );
    return id;
  }
}

/// The distances in the parts of a plan are ids on the device, and uuids
/// everywhere else.
List<_Json> _withDistances(List parts, Object? Function(Object? id) convert) {
  return [
    for (final part in parts.cast<_Json>())
      {
        ...part,
        if (part['type'] == 'timeTrial')
          'distanceId': convert(part['distanceId']),
        if (part['children'] case final List children)
          'children': _withDistances(children, convert),
      },
  ];
}

/// The ids and the uuids of what a record can refer to.
class _Links {
  _Links._(this.athletes, this.coaches, this.distances);

  static Future<_Links> load(AppDatabase db) async {
    Future<Map<int, String>> uuids(TableInfo table) async {
      final rows = await db
          .customSelect('SELECT id, uuid FROM ${table.actualTableName}')
          .get();
      return {
        for (final row in rows) row.read<int>('id'): row.read<String>('uuid'),
      };
    }

    return _Links._(
      await uuids(db.athletes),
      await uuids(db.coaches),
      await uuids(db.trialDistances),
    );
  }

  final Map<int, String> athletes;
  final Map<int, String> coaches;
  final Map<int, String> distances;

  late final _athleteIds = _inverse(athletes);
  late final _coachIds = _inverse(coaches);
  late final _distanceIds = _inverse(distances);

  static Map<String, int> _inverse(Map<int, String> uuids) => {
    for (final MapEntry(key: id, value: uuid) in uuids.entries) uuid: id,
  };

  int? athleteId(Object? uuid) => _athleteIds[uuid];
  int? coachId(Object? uuid) => _coachIds[uuid];
  int? distanceId(Object? uuid) => _distanceIds[uuid];
}
