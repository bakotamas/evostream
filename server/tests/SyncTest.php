<?php

declare(strict_types=1);

namespace EvoStream\Tests;

final class SyncTest extends ServerTestCase
{
    private const WORKOUT = [
        'name' => 'Résztáv 🚣',
        'parts' => [
            ['type' => 'group', 'id' => 1, 'repeat' => 4, 'rest' => null, 'children' => []],
            ['type' => 'work', 'id' => 2, 'durationMs' => null],
        ],
    ];

    private static function session(array $values = []): array
    {
        return array_replace([
            'workout' => self::WORKOUT,
            'status' => 'planned',
            'plannedAt' => 1798000000000,
            'startedAt' => null,
            'finishedAt' => null,
            'note' => '',
            'weather' => ['condition' => 'sunny', 'tempC' => -2, 'windMs' => 3.0, 'windDir' => null],
            'athleteIds' => [],
            'coachIds' => [],
            'runs' => [],
        ], $values);
    }

    private static function trialRun(array $entries, ?string $distance = null): array
    {
        return [
            'uuid' => self::uuid(),
            'partId' => 3,
            'round' => 0,
            'distanceId' => $distance,
            'distance' => $distance === null ? null : ['name' => 'Öbölkör', 'description' => '', 'meters' => 1850],
            'startMode' => 'handicap',
            'defaultIntervalMs' => 30000,
            'startedAt' => 1798000100000,
            'entries' => $entries,
        ];
    }

    private static function entry(int $position, string ...$athletes): array
    {
        sort($athletes);
        return [
            'uuid' => self::uuid(),
            'position' => $position,
            'athleteIds' => $athletes,
            'gapMs' => null,
            'offsetMs' => $position * 30000,
            'finishMs' => 400000 + $position,
            'status' => 'ok',
        ];
    }

    public function testEverythingComesBackAsItWasSent(): void
    {
        $anna = $this->addAthlete('Anna');
        $bence = $this->addAthlete('Bence');
        $coach = $this->pull()['records'][0]['uuid'];
        $people = [$anna, $bence];
        sort($people);
        $distance = self::uuid();
        $records = [
            self::record('trial_distances', $distance, [
                'name' => 'Öbölkör', 'description' => 'Kétszer a bóját', 'meters' => 1850, 'archived' => true,
            ]),
            self::record('workouts', self::uuid(), self::WORKOUT),
            self::record('sessions', self::uuid(), self::session([
                'status' => 'finished',
                'note' => "Szél\nés 'idézet'",
                'athleteIds' => $people,
                'coachIds' => [$coach],
                'runs' => [
                    self::trialRun([self::entry(0, $anna), self::entry(1, $bence)], $distance),
                    self::trialRun([self::entry(0, $anna, $bence)]),
                ],
            ])),
            self::record('sessions', self::uuid(), self::session(['weather' => null])),
        ];
        $since = $this->pull()['rev'];
        self::assertSame(
            [['rev' => $since + 1], ['rev' => $since + 2], ['rev' => $since + 3], ['rev' => $since + 4]],
            $this->push(...$records),
        );

        $pulled = $this->pull($since);
        self::assertFalse($pulled['more']);
        self::assertSame($since + 4, $pulled['rev']);
        foreach ($records as $i => $record) {
            self::assertSame(array_replace($record, ['rev' => $since + 1 + $i]), $pulled['records'][$i]);
        }
        self::assertSame(['records' => [], 'rev' => $since + 4, 'more' => false], $this->pull($since + 4));
    }

    public function testUpdateAndConflict(): void
    {
        $uuid = self::uuid();
        [$first] = $this->push(self::record('athletes', $uuid, self::person('Anna')));
        [$second] = $this->push(self::record('athletes', $uuid, self::person('Anna B.'), $first['rev']));
        self::assertSame($first['rev'] + 1, $second['rev']);

        [$late] = $this->push(self::record('athletes', $uuid, self::person('Anna C.'), $first['rev']));
        self::assertSame(['name' => 'Anna B.', 'archived' => false], $late['conflict']['data']);
        self::assertSame($second['rev'], $late['conflict']['rev']);
        // The merged one goes in place of that.
        [$merged] = $this->push(self::record('athletes', $uuid, self::person('Anna C.'), $second['rev']));
        self::assertSame($second['rev'] + 1, $merged['rev']);
        self::assertSame(1, $this->db->value('SELECT COUNT(*) FROM {athletes}'));
    }

    public function testSendingAgainAfterALostAnswer(): void
    {
        $anna = $this->addAthlete('Anna');
        $session = self::record('sessions', self::uuid(), self::session([
            'athleteIds' => [$anna],
            'runs' => [self::trialRun([self::entry(0, $anna)])],
        ]));
        $first = $this->push($session);
        self::assertSame($first, $this->push($session));
        self::assertSame($first[0]['rev'], $this->pull()['rev']);
    }

    public function testDeletion(): void
    {
        $uuid = self::uuid();
        [$new] = $this->push(self::record('workouts', $uuid, self::WORKOUT));
        [$deleted] = $this->push(self::record('workouts', $uuid, null, $new['rev']));
        $pulled = $this->pull($new['rev'])['records'];
        self::assertSame([self::record('workouts', $uuid, null, $deleted['rev'])], $pulled);
        // Again, after a lost answer.
        self::assertSame([$deleted], $this->push(self::record('workouts', $uuid, null, $new['rev'])));

        // Another device changed it meanwhile, and that is the stronger.
        [$late] = $this->push(self::record('workouts', $uuid, self::WORKOUT, $new['rev']));
        self::assertTrue($late['conflict']['deleted']);
        [$back] = $this->push(self::record('workouts', $uuid, self::WORKOUT, $deleted['rev']));
        self::assertSame(self::WORKOUT, $this->pull($deleted['rev'])['records'][0]['data']);
        self::assertSame($deleted['rev'] + 1, $back['rev']);

        self::assertSame([['rev' => null]], $this->push(self::record('workouts', self::uuid(), null)));
    }

    public function testDeletionDoesNotWinOverAChange(): void
    {
        $uuid = self::uuid();
        [$new] = $this->push(self::record('sessions', $uuid, self::session()));
        $this->push(self::record('sessions', $uuid, self::session(['note' => 'Jó volt']), $new['rev']));
        [$late] = $this->push(self::record('sessions', $uuid, null, $new['rev']));
        self::assertSame('Jó volt', $late['conflict']['data']['note']);
        self::assertFalse($this->pull($new['rev'])['records'][0]['deleted']);
    }

    public function testABadRecordDoesNotHoldUpTheRest(): void
    {
        $before = $this->pull()['rev'];
        $results = $this->push(
            self::record('athletes', self::uuid(), ['name' => 5, 'archived' => false]),
            self::record('sessions', self::uuid(), self::session(['athleteIds' => [self::uuid()]])),
            self::record('sessions', self::uuid(), self::session(['status' => 'unknown'])),
            self::record('users', self::uuid(), []),
            self::record('athletes', 'x', self::person('Anna')),
            self::record('athletes', self::uuid(), self::person('Anna')),
        );
        self::assertSame(
            ['invalid', 'unknown_reference', 'invalid', 'invalid', 'invalid'],
            array_column($results, 'error'),
        );
        // What was started of the session is gone.
        $records = $this->pull($before)['records'];
        self::assertSame(['athletes'], array_column($records, 'type'));
        self::assertSame($results[5]['rev'], $records[0]['rev']);
    }

    public function testPages(): void
    {
        $uuids = [];
        for ($i = 0; $i < 3; $i++) {
            $page = array_map(fn () => self::uuid(), range(1, $i === 2 ? 49 : 100));
            $this->push(...array_map(fn ($uuid) => self::record('athletes', $uuid, self::person('A')), $page));
            $uuids = [...$uuids, ...$page];
        }
        $pulled = [];
        $since = 0;
        $sizes = [];
        do {
            $page = $this->pull($since);
            $since = $page['rev'];
            $sizes[] = count($page['records']);
            $pulled = [...$pulled, ...array_column($page['records'], 'uuid')];
        } while ($page['more']);
        self::assertSame([100, 100, 50], $sizes);
        self::assertSame($uuids, array_slice($pulled, 1));

        $tooMany = array_fill(0, 101, self::record('athletes', self::uuid(), self::person('A')));
        $this->assertFails(422, 'invalid', 'POST', 'sync/push', ['records' => $tooMany], $this->coach);
        $this->assertFails(422, 'invalid', 'GET', 'sync/pull', ['since' => 'x'], $this->coach);
    }

    public function testAnAthleteSeesOnlyTheirOwn(): void
    {
        $anna = $this->addAthlete('Anna');
        $bence = $this->addAthlete('Bence');
        $csaba = $this->addAthlete('Csaba');
        $token = $this->joinAs('anna', $anna);
        $own = self::uuid();
        $data = self::session([
            'athleteIds' => [$anna, $bence, $csaba],
            'runs' => [
                self::trialRun([self::entry(0, $bence), self::entry(1, $anna, $csaba)]),
                self::trialRun([self::entry(0, $bence)]),
            ],
        ]);
        [, $saved] = $this->push(
            self::record('workouts', self::uuid(), self::WORKOUT),
            self::record('sessions', $own, $data),
            self::record('sessions', self::uuid(), self::session(['athleteIds' => [$bence], 'note' => 'Titok'])),
        );

        $pulled = $this->pull(0, $token);
        self::assertSame(
            ['coaches', 'athletes', 'athletes', 'athletes', 'sessions', 'sessions'],
            array_column($pulled['records'], 'type'),
        );
        [$mine, $other] = array_slice($pulled['records'], 4);
        self::assertSame($own, $mine['uuid']);
        self::assertCount(1, $mine['data']['runs']);
        self::assertSame([$data['runs'][0]['entries'][1]], $mine['data']['runs'][0]['entries']);
        self::assertTrue($other['deleted']);
        self::assertNull($other['data']);

        // Once taken out of it, the session is gone from their device.
        $data['athleteIds'] = [$bence, $csaba];
        $this->push(self::record('sessions', $own, $data, $saved['rev']));
        $pulled = $this->pull($pulled['rev'], $token);
        self::assertSame([$own], array_column($pulled['records'], 'uuid'));
        self::assertTrue($pulled['records'][0]['deleted']);
    }
}
