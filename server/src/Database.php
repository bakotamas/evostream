<?php

declare(strict_types=1);

namespace EvoStream;

use PDO;
use PDOStatement;

/**
 * The database of the team. In every query a table is written as {name}, to
 * get the prefix set at the installation.
 */
final class Database
{
    private readonly PDO $pdo;
    private readonly string $prefix;

    /** @param array{host: string, database: string, user: string, password: string, prefix: string} $config */
    public function __construct(array $config)
    {
        $this->prefix = $config['prefix'];
        [$host, $port] = explode(':', $config['host']) + [1 => '3306'];
        $this->pdo = new PDO(
            "mysql:host=$host;port=$port;dbname={$config['database']};charset=utf8mb4",
            $config['user'],
            $config['password'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ],
        );
        // Some hosts turn it off, and values that do not fit would be cut.
        $this->pdo->exec("SET SESSION sql_mode = 'STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION'");
    }

    /** @param list<mixed> $values */
    public function run(string $sql, array $values = []): PDOStatement
    {
        $statement = $this->pdo->prepare($this->withPrefix($sql));
        $statement->execute($values);
        return $statement;
    }

    /** @return list<array<string, mixed>> */
    public function rows(string $sql, array $values = []): array
    {
        return $this->run($sql, $values)->fetchAll();
    }

    /** @return array<string, mixed>|null */
    public function row(string $sql, array $values = []): ?array
    {
        return $this->run($sql, $values)->fetch() ?: null;
    }

    /** The first column of every row. */
    public function column(string $sql, array $values = []): array
    {
        return $this->run($sql, $values)->fetchAll(PDO::FETCH_COLUMN);
    }

    /** The first column of the first row, null when there is none. */
    public function value(string $sql, array $values = []): mixed
    {
        return $this->column($sql, $values)[0] ?? null;
    }

    /**
     * Gives the id of the new row.
     *
     * @param array<string, mixed> $values by column
     */
    public function insert(string $table, array $values): int
    {
        $columns = implode(', ', array_keys($values));
        $marks = implode(', ', array_fill(0, count($values), '?'));
        $this->run("INSERT INTO {{$table}} ($columns) VALUES ($marks)", array_values($values));
        return (int) $this->pdo->lastInsertId();
    }

    /** @param array<string, mixed> $values by column */
    public function update(string $table, int $id, array $values): void
    {
        $sets = implode(', ', array_map(fn ($column) => "$column = ?", array_keys($values)));
        $this->run("UPDATE {{$table}} SET $sets WHERE id = ?", [...array_values($values), $id]);
    }

    /**
     * @template T
     * @param callable(): T $action
     * @return T
     */
    public function transaction(callable $action): mixed
    {
        $this->pdo->beginTransaction();
        try {
            $result = $action();
            $this->pdo->commit();
            return $result;
        } catch (\Throwable $e) {
            $this->pdo->rollBack();
            throw $e;
        }
    }

    /** The version of the tables, 0 before the installation. */
    public function version(): int
    {
        $exists = $this->value(
            'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name = ?',
            [$this->withPrefix('{state}')],
        );
        return $exists ? (int) $this->value('SELECT version FROM {state}') : 0;
    }

    /** The version of the tables this release works with. */
    public static function latestVersion(): int
    {
        return count(glob(__DIR__ . '/schema/*.sql'));
    }

    /** Brings the tables up to date. Can be run again when it failed. */
    public function migrate(): void
    {
        // Such statements cannot be in a transaction, so that would not keep
        // two of these apart.
        $lock = 'evostream_' . md5($this->value('SELECT DATABASE()') . $this->prefix);
        if ($this->value('SELECT GET_LOCK(?, 10)', [$lock]) !== 1) {
            throw new ApiError(503, 'busy');
        }
        try {
            for ($version = $this->version() + 1; $version <= self::latestVersion(); $version++) {
                $sql = file_get_contents(__DIR__ . "/schema/$version.sql");
                foreach (preg_split('/;\s*$/m', $sql, flags: PREG_SPLIT_NO_EMPTY) as $statement) {
                    if (trim($statement) !== '') {
                        $this->pdo->exec($this->withPrefix($statement));
                    }
                }
                $this->run('UPDATE {state} SET version = ?', [$version]);
            }
        } finally {
            $this->value('SELECT RELEASE_LOCK(?)', [$lock]);
        }
    }

    private function withPrefix(string $sql): string
    {
        return preg_replace('/\{(\w+)\}/', $this->prefix . '$1', $sql);
    }
}
