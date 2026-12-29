<?php

declare(strict_types=1);

namespace EvoStream\Tests;

use EvoStream\Accounts;
use EvoStream\Api;
use EvoStream\Database;
use EvoStream\Input;
use PHPUnit\Framework\TestCase;

/** Starts each test as after the installation, with the first coach "edzo". */
abstract class ServerTestCase extends TestCase
{
    protected const PASSWORD = 'titkos-jelszo';

    /** In an order the keys allow. The other tables are emptied along with these. */
    private const TABLES = [
        'attempts', 'invites', 'users', 'sessions', 'workouts', 'trial_distances', 'coaches', 'athletes',
    ];

    private static bool $hasTables = false;

    protected Database $db;
    protected string $coach;
    protected string $ip = '10.0.0.1';

    protected static function config(): array
    {
        return [
            'host' => getenv('DB_HOST'),
            'database' => getenv('DB_DATABASE'),
            'user' => getenv('DB_USER'),
            'password' => getenv('DB_PASSWORD'),
            'prefix' => 'test_',
        ];
    }

    /** Drops every table of the tests. */
    protected static function emptyDatabase(): Database
    {
        $config = self::config();
        [$host, $port] = explode(':', $config['host']) + [1 => '3306'];
        $pdo = new \PDO("mysql:host=$host;port=$port", $config['user'], $config['password']);
        $pdo->exec("CREATE DATABASE IF NOT EXISTS {$config['database']}");
        $db = new Database($config);
        $db->run('SET FOREIGN_KEY_CHECKS = 0');
        $tables = $db->column(
            "SELECT table_name FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name LIKE 'test\\_%'",
        );
        foreach ($tables as $table) {
            $db->run("DROP TABLE $table");
        }
        $db->run('SET FOREIGN_KEY_CHECKS = 1');
        return $db;
    }

    protected function setUp(): void
    {
        // Making the tables takes seconds, so they are only emptied after.
        $this->db = self::$hasTables ? new Database(self::config()) : self::emptyDatabase();
        $this->db->migrate();
        self::$hasTables = true;
        foreach (self::TABLES as $table) {
            $this->db->run("DELETE FROM {{$table}}");
        }
        $this->db->run('UPDATE {state} SET rev = 0');
        $this->db->transaction(fn () => (new Accounts($this->db))->createFirstCoach(
            'Edző Éva',
            new Input((object) ['username' => 'edzo', 'password' => self::PASSWORD]),
        ));
        $this->coach = $this->ok('POST', 'login', self::credentials('edzo'))['token'];
    }

    protected static function credentials(string $username, string $password = self::PASSWORD): array
    {
        return ['username' => $username, 'password' => $password, 'device' => 'Teszt telefon'];
    }

    /** @return array{int, array<string, mixed>} the status and the body, as the app would decode it */
    protected function request(string $method, string $route, array $data = [], ?string $token = null): array
    {
        [$status, $body] = (new Api(self::config()))->handle(
            $method,
            ['r' => $route] + ($method === 'GET' ? $data : []),
            json_encode((object) $data, \EvoStream\JSON),
            $token,
            $this->ip,
        );
        return [$status, json_decode(json_encode($body, \EvoStream\JSON), true)];
    }

    protected function ok(string $method, string $route, array $data = [], ?string $token = null): array
    {
        [$status, $body] = $this->request($method, $route, $data, $token);
        self::assertSame(200, $status, json_encode($body));
        return $body;
    }

    protected function assertFails(
        int $status,
        string $error,
        string $method,
        string $route,
        array $data = [],
        ?string $token = null,
    ): void {
        [$actual, $body] = $this->request($method, $route, $data, $token);
        self::assertSame([$status, $error], [$actual, $body['error'] ?? null]);
    }

    protected static function uuid(): string
    {
        return vsprintf('%s%s-%s-%s-%s-%s%s%s', str_split(bin2hex(random_bytes(16)), 4));
    }

    protected static function record(string $type, string $uuid, ?array $data, ?int $rev = null): array
    {
        return ['type' => $type, 'uuid' => $uuid, 'rev' => $rev, 'deleted' => $data === null, 'data' => $data];
    }

    protected static function person(string $name): array
    {
        return ['name' => $name, 'archived' => false];
    }

    protected function push(array ...$records): array
    {
        return $this->ok('POST', 'sync/push', ['records' => $records], $this->coach)['results'];
    }

    protected function pull(int $since = 0, ?string $token = null): array
    {
        return $this->ok('GET', 'sync/pull', ['since' => (string) $since], $token ?? $this->coach);
    }

    /** Gives the uuid of the new athlete. */
    protected function addAthlete(string $name): string
    {
        $uuid = self::uuid();
        self::assertArrayHasKey('rev', $this->push(self::record('athletes', $uuid, self::person($name)))[0]);
        return $uuid;
    }

    protected function invite(string $profile, string $role = 'athlete'): string
    {
        return $this->ok('POST', 'invites', ['role' => $role, 'profileId' => $profile], $this->coach)['code'];
    }

    /** Gives the token of the new account. */
    protected function joinAs(string $username, string $profile, string $role = 'athlete'): string
    {
        $code = $this->invite($profile, $role);
        return $this->ok('POST', 'join', ['code' => $code] + self::credentials($username))['token'];
    }
}
