<?php

declare(strict_types=1);

namespace EvoStream;

/**
 * Takes the changes of the devices, and gives them those of the others.
 *
 * Each change gets the next number of a counter as the revision of its
 * record, so a device only has to ask for what is after the last one it saw.
 * Records are told apart by their uuid, and refer to each other by that too.
 */
final class Sync
{
    /** Each may only refer to the ones before it. */
    private const TYPES = ['athletes', 'coaches', 'trial_distances', 'workouts', 'sessions'];

    /** The most records in a request or a response. */
    public const PAGE = 100;

    public function __construct(private readonly Database $db)
    {
    }

    /** Saves changed records. What became of each is told one by one. */
    public function push(Input $input): array
    {
        $records = $input->objects('records');
        if (count($records) > self::PAGE) {
            throw ApiError::invalid('Too many records');
        }
        return $this->db->transaction(function () use ($records) {
            // The lock keeps the uploads one after the other until the end of
            // the transaction. Otherwise a lower revision could get saved
            // after a higher one, and a device would never see it.
            $rev = $this->lockRev();
            $results = [];
            foreach ($records as $record) {
                $this->db->run('SAVEPOINT record');
                try {
                    $results[] = $this->save($record, $rev);
                } catch (ApiError $e) {
                    // One bad record must not hold up the rest.
                    $this->db->run('ROLLBACK TO SAVEPOINT record');
                    $results[] = ['error' => $e->error, 'detail' => $e->getMessage()];
                }
            }
            $this->db->run('UPDATE {state} SET rev = ?', [$rev]);
            return ['results' => $results];
        });
    }

    /**
     * The changes after a revision, in their order.
     *
     * @param array<string, mixed> $user
     */
    public function pull(array $user, int $since): array
    {
        $types = $user['coach_id'] !== null ? self::TYPES : array_diff(self::TYPES, ['workouts']);
        // All is read in one transaction, to be from the same moment.
        return $this->db->transaction(function () use ($user, $since, $types) {
            $changes = $this->db->rows(
                implode(' UNION ALL ', array_map(
                    fn ($type) => "SELECT '$type' AS type, id, rev FROM {{$type}} WHERE rev > ?",
                    $types,
                )) . ' ORDER BY rev LIMIT ' . (self::PAGE + 1),
                array_fill(0, count($types), $since),
            );
            $page = array_slice($changes, 0, self::PAGE);
            return [
                'records' => array_map(
                    fn ($change) => $this->read($change['type'], $change['id'], $user),
                    $page,
                ),
                'rev' => $page === [] ? $since : end($page)['rev'],
                'more' => count($changes) > self::PAGE,
            ];
        });
    }

    /** Gives the id of the new coach. Has to be in a transaction. */
    public function addCoach(string $name): int
    {
        $rev = $this->lockRev() + 1;
        $this->db->run('UPDATE {state} SET rev = ?', [$rev]);
        // A random (version 4) uuid.
        $bytes = random_bytes(16);
        $bytes[6] = chr(ord($bytes[6]) & 0x0f | 0x40);
        $bytes[8] = chr(ord($bytes[8]) & 0x3f | 0x80);
        return $this->db->insert('coaches', [
            'uuid' => vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex($bytes), 4)),
            'rev' => $rev,
            'name' => $name,
            'archived' => 0,
        ]);
    }

    private function lockRev(): int
    {
        return $this->db->value('SELECT rev FROM {state} FOR UPDATE');
    }

    /** Saves a record as revision [$rev] + 1, if there is anything to save. */
    private function save(Input $record, int &$rev): array
    {
        $type = $record->oneOf('type', self::TYPES);
        $uuid = $record->uuid('uuid');
        $basedOn = $record->intOrNull('rev', PHP_INT_MAX);
        $deleted = $record->bool('deleted');
        $data = $deleted ? null : $this->check($type, new Input($record->object('data')));

        $stored = $this->db->row("SELECT id, rev FROM {{$type}} WHERE uuid = ?", [$uuid]);
        if ($stored === null) {
            // Deleted before it was ever uploaded.
            if ($deleted) {
                return ['rev' => null];
            }
            $this->write($type, null, ['uuid' => $uuid, 'rev' => ++$rev], $data);
            return ['rev' => $rev];
        }

        $current = $this->read($type, $stored['id']);
        // The app sends a record again when it did not get the answer.
        if (json_encode($current['data'], JSON) === json_encode($data, JSON)) {
            return ['rev' => $stored['rev']];
        }
        if ($stored['rev'] !== $basedOn) {
            return ['conflict' => $current];
        }
        if ($deleted) {
            $this->db->update($type, $stored['id'], ['rev' => ++$rev, 'deleted' => 1]);
        } else {
            $this->write($type, $stored['id'], ['rev' => ++$rev, 'deleted' => 0], $data);
        }
        return ['rev' => $rev];
    }

    /**
     * A record as the app gets it. An athlete gets a session they are not in
     * as if it was deleted, for they may have been in it before.
     *
     * @param array<string, mixed>|null $user who gets it, null for a coach
     */
    private function read(string $type, int $id, ?array $user = null): array
    {
        $row = $this->db->row("SELECT * FROM {{$type}} WHERE id = ?", [$id]);
        $data = $row['deleted'] ? null : match ($type) {
            'athletes', 'coaches' => [
                'name' => $row['name'],
                'archived' => (bool) $row['archived'],
            ],
            'trial_distances' => [
                'name' => $row['name'],
                'description' => $row['description'],
                'meters' => $row['meters'],
                'archived' => (bool) $row['archived'],
            ],
            'workouts' => [
                'name' => $row['name'],
                'parts' => json_decode($row['parts']),
            ],
            'sessions' => $this->readSession($row),
        };
        if ($type === 'sessions' && $data !== null && $user !== null && $user['athlete_id'] !== null) {
            $data = self::forAthlete($data, $user['uuid']);
        }
        return [
            'type' => $type,
            'uuid' => $row['uuid'],
            'rev' => $row['rev'],
            'deleted' => $data === null,
            'data' => $data,
        ];
    }

    private function readSession(array $row): array
    {
        $id = $row['id'];
        $runs = $this->db->rows(
            'SELECT r.*, d.uuid AS distance_uuid FROM {trial_runs} r'
            . ' LEFT JOIN {trial_distances} d ON d.id = r.distance_id WHERE r.session_id = ? ORDER BY r.id',
            [$id],
        );
        $entries = [];
        $athletes = [];
        if ($runs !== []) {
            $rows = $this->db->rows(
                'SELECT l.entry_id, a.uuid FROM {trial_entry_athletes} l'
                . ' JOIN {trial_entries} e ON e.id = l.entry_id JOIN {trial_runs} r ON r.id = e.run_id'
                . ' JOIN {athletes} a ON a.id = l.athlete_id WHERE r.session_id = ? ORDER BY a.uuid',
                [$id],
            );
            foreach ($rows as $link) {
                $athletes[$link['entry_id']][] = $link['uuid'];
            }
            $rows = $this->db->rows(
                'SELECT e.* FROM {trial_entries} e JOIN {trial_runs} r ON r.id = e.run_id'
                . ' WHERE r.session_id = ? ORDER BY e.position',
                [$id],
            );
            foreach ($rows as $entry) {
                $entries[$entry['run_id']][] = [
                    'uuid' => $entry['uuid'],
                    'position' => $entry['position'],
                    'athleteIds' => $athletes[$entry['id']] ?? [],
                    'gapMs' => $entry['gap_ms'],
                    'offsetMs' => $entry['offset_ms'],
                    'finishMs' => $entry['finish_ms'],
                    'status' => $entry['status'],
                ];
            }
        }
        return [
            'workout' => json_decode($row['workout']),
            'status' => $row['status'],
            'plannedAt' => $row['planned_at'],
            'startedAt' => $row['started_at'],
            'finishedAt' => $row['finished_at'],
            'note' => $row['note'],
            'weather' => $row['weather'] === null ? null : json_decode($row['weather']),
            'athleteIds' => $this->db->column(
                'SELECT a.uuid FROM {session_athletes} l JOIN {athletes} a ON a.id = l.athlete_id'
                . ' WHERE l.session_id = ? ORDER BY a.uuid',
                [$id],
            ),
            'coachIds' => $this->db->column(
                'SELECT c.uuid FROM {session_coaches} l JOIN {coaches} c ON c.id = l.coach_id'
                . ' WHERE l.session_id = ? ORDER BY c.uuid',
                [$id],
            ),
            'runs' => array_map(fn ($run) => [
                'uuid' => $run['uuid'],
                'partId' => $run['part_id'],
                'round' => $run['round'],
                'distanceId' => $run['distance_uuid'],
                'distance' => $run['distance'] === null ? null : json_decode($run['distance']),
                'startMode' => $run['start_mode'],
                'defaultIntervalMs' => $run['default_interval_ms'],
                'startedAt' => $run['started_at'],
                'entries' => $entries[$run['id']] ?? [],
            ], $runs),
        ];
    }

    /** A session without the times of others, null for those not in it. */
    private static function forAthlete(array $session, string $athlete): ?array
    {
        if (!in_array($athlete, $session['athleteIds'], true)) {
            return null;
        }
        $runs = [];
        foreach ($session['runs'] as $run) {
            $run['entries'] = array_values(array_filter(
                $run['entries'],
                fn ($entry) => in_array($athlete, $entry['athleteIds'], true),
            ));
            if ($run['entries'] !== []) {
                $runs[] = $run;
            }
        }
        return ['runs' => $runs] + $session;
    }

    /** The data of a record just as [read] would give it. */
    private function check(string $type, Input $data): array
    {
        return match ($type) {
            'athletes', 'coaches' => [
                'name' => $data->text('name'),
                'archived' => $data->bool('archived'),
            ],
            'trial_distances' => [
                'name' => $data->text('name'),
                'description' => $data->text('description'),
                'meters' => $data->intOrNull('meters'),
                'archived' => $data->bool('archived'),
            ],
            'workouts' => [
                'name' => $data->text('name'),
                'parts' => $data->items('parts'),
            ],
            'sessions' => [
                'workout' => $data->object('workout'),
                'status' => $data->oneOf('status', ['planned', 'running', 'finished']),
                'plannedAt' => $data->timeOrNull('plannedAt'),
                'startedAt' => $data->timeOrNull('startedAt'),
                'finishedAt' => $data->timeOrNull('finishedAt'),
                'note' => $data->text('note'),
                'weather' => $data->objectOrNull('weather'),
                'athleteIds' => $data->uuids('athleteIds'),
                'coachIds' => $data->uuids('coachIds'),
                'runs' => array_map(fn (Input $run) => [
                    'uuid' => $run->uuid('uuid'),
                    'partId' => $run->int('partId'),
                    'round' => $run->int('round'),
                    'distanceId' => $run->uuidOrNull('distanceId'),
                    'distance' => $run->objectOrNull('distance'),
                    'startMode' => $run->oneOf('startMode', ['mass', 'handicap']),
                    'defaultIntervalMs' => $run->intOrNull('defaultIntervalMs'),
                    'startedAt' => $run->timeOrNull('startedAt'),
                    'entries' => array_map(fn (Input $entry) => [
                        'uuid' => $entry->uuid('uuid'),
                        'position' => $entry->int('position'),
                        'athleteIds' => $entry->uuids('athleteIds'),
                        'gapMs' => $entry->intOrNull('gapMs'),
                        'offsetMs' => $entry->int('offsetMs'),
                        'finishMs' => $entry->intOrNull('finishMs'),
                        'status' => $entry->oneOf('status', ['ok', 'didNotStart', 'didNotFinish']),
                    ], $run->objects('entries')),
                ], $data->objects('runs')),
            ],
        };
    }

    /**
     * Writes the checked [$data] to a new row, or to the one with [$id].
     *
     * @param array<string, mixed> $columns those not in the data
     */
    private function write(string $type, ?int $id, array $columns, array $data): void
    {
        $columns += match ($type) {
            'athletes', 'coaches', 'trial_distances' => ['archived' => (int) $data['archived']] + $data,
            'workouts' => ['name' => $data['name'], 'parts' => json_encode($data['parts'], JSON)],
            'sessions' => [
                'workout' => json_encode($data['workout'], JSON),
                'status' => $data['status'],
                'planned_at' => $data['plannedAt'],
                'started_at' => $data['startedAt'],
                'finished_at' => $data['finishedAt'],
                'note' => $data['note'],
                'weather' => $data['weather'] === null ? null : json_encode($data['weather'], JSON),
            ],
        };
        if ($id === null) {
            $id = $this->db->insert($type, $columns);
        } else {
            $this->db->update($type, $id, $columns);
        }
        if ($type === 'sessions') {
            $this->writeSessionParts($id, $data);
        }
    }

    private function writeSessionParts(int $id, array $data): void
    {
        $this->db->run('DELETE FROM {session_athletes} WHERE session_id = ?', [$id]);
        $this->db->run('DELETE FROM {session_coaches} WHERE session_id = ?', [$id]);
        // Their entries go along with them.
        $this->db->run('DELETE FROM {trial_runs} WHERE session_id = ?', [$id]);

        foreach ($data['athleteIds'] as $uuid) {
            $this->db->insert('session_athletes', [
                'session_id' => $id,
                'athlete_id' => $this->idOf('athletes', $uuid),
            ]);
        }
        foreach ($data['coachIds'] as $uuid) {
            $this->db->insert('session_coaches', [
                'session_id' => $id,
                'coach_id' => $this->idOf('coaches', $uuid),
            ]);
        }
        foreach ($data['runs'] as $run) {
            $runId = $this->db->insert('trial_runs', [
                'uuid' => $run['uuid'],
                'session_id' => $id,
                'part_id' => $run['partId'],
                'round' => $run['round'],
                'distance_id' => $run['distanceId'] === null
                    ? null
                    : $this->idOf('trial_distances', $run['distanceId']),
                'distance' => $run['distance'] === null ? null : json_encode($run['distance'], JSON),
                'start_mode' => $run['startMode'],
                'default_interval_ms' => $run['defaultIntervalMs'],
                'started_at' => $run['startedAt'],
            ]);
            foreach ($run['entries'] as $entry) {
                $entryId = $this->db->insert('trial_entries', [
                    'uuid' => $entry['uuid'],
                    'run_id' => $runId,
                    'position' => $entry['position'],
                    'gap_ms' => $entry['gapMs'],
                    'offset_ms' => $entry['offsetMs'],
                    'finish_ms' => $entry['finishMs'],
                    'status' => $entry['status'],
                ]);
                foreach ($entry['athleteIds'] as $uuid) {
                    $this->db->insert('trial_entry_athletes', [
                        'entry_id' => $entryId,
                        'athlete_id' => $this->idOf('athletes', $uuid),
                    ]);
                }
            }
        }
    }

    private function idOf(string $type, string $uuid): int
    {
        return $this->db->value("SELECT id FROM {{$type}} WHERE uuid = ?", [$uuid])
            ?? throw new ApiError(422, 'unknown_reference', "$type $uuid");
    }
}
