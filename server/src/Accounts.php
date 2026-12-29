<?php

declare(strict_types=1);

namespace EvoStream;

/** Who may use the server, and from which devices. */
final class Accounts
{
    private const MINUTE = 60 * 1000;
    private const DAY = 24 * 60 * self::MINUTE;

    private const INVITE_LIFE = 7 * self::DAY;

    /** A device not used for this long has to log in again. */
    private const TOKEN_LIFE = 180 * self::DAY;

    /** Failed logins are counted for this long. */
    private const ATTEMPT_LIFE = 15 * self::MINUTE;
    private const ATTEMPTS_PER_USERNAME = 10;

    /** Higher, as a whole team may be on the same wifi. */
    private const ATTEMPTS_PER_IP = 30;

    /** Without those that look alike: I, L, O and U. */
    private const CODE_CHARS = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

    private const USER = 'SELECT u.id, u.username, u.coach_id, u.athlete_id,'
        . ' COALESCE(c.uuid, a.uuid) AS uuid, COALESCE(c.name, a.name) AS name'
        . ' FROM {users} u'
        . ' LEFT JOIN {coaches} c ON c.id = u.coach_id'
        . ' LEFT JOIN {athletes} a ON a.id = u.athlete_id';

    public function __construct(private readonly Database $db)
    {
    }

    /**
     * The user of a device, with the id of its token.
     *
     * @return array<string, mixed>
     */
    public function authenticate(?string $token): array
    {
        $found = $token === null ? null : $this->db->row(
            'SELECT id, user_id, used_at FROM {tokens} WHERE hash = ? AND used_at > ?',
            [hash('sha256', $token), now() - self::TOKEN_LIFE],
        );
        if ($found === null) {
            throw new ApiError(401, 'unauthorized');
        }
        if ($found['used_at'] < now() - 60 * self::MINUTE) {
            $this->db->update('tokens', $found['id'], ['used_at' => now()]);
        }
        $user = $this->db->row(self::USER . ' WHERE u.id = ?', [$found['user_id']]);
        return $user + ['token_id' => $found['id']];
    }

    /** @param array<string, mixed> $user */
    public static function describe(array $user): array
    {
        return [
            'id' => $user['id'],
            'username' => $user['username'],
            'role' => $user['coach_id'] !== null ? 'coach' : 'athlete',
            'profileId' => $user['uuid'],
            'name' => $user['name'],
        ];
    }

    public function login(Input $input, string $ip): array
    {
        $username = self::username($input);
        $password = $input->text('password');
        $device = self::device($input);

        $this->cleanUp();
        $attempt = $this->countAttempt($ip, $username);
        $user = $this->db->row('SELECT id, password FROM {users} WHERE username = ?', [$username]);
        if (!self::isPassword($password)) {
            throw new ApiError(401, 'wrong_credentials');
        }
        if ($user === null) {
            // Takes as long as to check one, not to tell which names exist.
            password_hash($password, PASSWORD_DEFAULT);
            throw new ApiError(401, 'wrong_credentials');
        }
        if (!password_verify($password, $user['password'])) {
            throw new ApiError(401, 'wrong_credentials');
        }
        $this->db->run('DELETE FROM {attempts} WHERE id = ? OR username = ?', [$attempt, $username]);
        return $this->signIn($user['id'], $device);
    }

    /**
     * Makes the account an invite is for. If the person has one already, it
     * gets the new name and password, and its devices are signed out.
     */
    public function join(Input $input, string $ip): array
    {
        $code = self::normalizeCode($input->text('code'));
        $username = self::username($input);
        $password = self::newPassword($input);
        $device = self::device($input);

        $this->cleanUp();
        $attempt = $this->countAttempt($ip, null);
        $password = password_hash($password, PASSWORD_DEFAULT);
        $userId = $this->db->transaction(function () use ($code, $username, $password) {
            $invite = $this->db->row(
                'SELECT id, coach_id, athlete_id FROM {invites} WHERE hash = ? AND expires_at > ? FOR UPDATE',
                [hash('sha256', $code), now()],
            ) ?? throw new ApiError(403, 'wrong_code');
            $this->db->run('DELETE FROM {invites} WHERE id = ?', [$invite['id']]);

            $values = ['username' => $username, 'password' => $password];
            $userId = $this->db->value(
                'SELECT id FROM {users} WHERE coach_id = ? OR athlete_id = ?',
                [$invite['coach_id'], $invite['athlete_id']],
            );
            try {
                if ($userId === null) {
                    return $this->db->insert('users', $values + [
                        'coach_id' => $invite['coach_id'],
                        'athlete_id' => $invite['athlete_id'],
                    ]);
                }
                $this->db->update('users', $userId, $values);
            } catch (\PDOException $e) {
                throw $e->getCode() === '23000' ? new ApiError(409, 'username_taken') : $e;
            }
            $this->db->run('DELETE FROM {tokens} WHERE user_id = ?', [$userId]);
            return $userId;
        });
        $this->db->run('DELETE FROM {attempts} WHERE id = ?', [$attempt]);
        return $this->signIn($userId, $device);
    }

    /** Makes the account of the first coach, at the installation. */
    public function createFirstCoach(string $name, Input $input): void
    {
        $values = [
            'username' => self::username($input),
            'password' => password_hash(self::newPassword($input), PASSWORD_DEFAULT),
        ];
        $values['coach_id'] = (new Sync($this->db))->addCoach($name);
        $this->db->insert('users', $values);
    }

    public function logout(array $user): array
    {
        $this->db->run('DELETE FROM {tokens} WHERE id = ?', [$user['token_id']]);
        return [];
    }

    /** Gives a new code for a person, in place of the one before. */
    public function invite(Input $input): array
    {
        $role = $input->oneOf('role', ['coach', 'athlete']);
        $table = $role === 'coach' ? 'coaches' : 'athletes';
        $personId = $this->db->value(
            "SELECT id FROM {{$table}} WHERE uuid = ? AND deleted = 0",
            [$input->uuid('profileId')],
        ) ?? throw new ApiError(404, 'unknown_profile');

        $code = '';
        for ($i = 0; $i < 10; $i++) {
            $code .= self::CODE_CHARS[random_int(0, strlen(self::CODE_CHARS) - 1)];
        }
        $expiresAt = now() + self::INVITE_LIFE;
        $this->db->run(
            "REPLACE INTO {invites} (hash, {$role}_id, expires_at) VALUES (?, ?, ?)",
            [hash('sha256', $code), $personId, $expiresAt],
        );
        return [
            'code' => substr($code, 0, 5) . '-' . substr($code, 5),
            'expiresAt' => $expiresAt,
        ];
    }

    /** The invites not used yet. Their codes are not known any more. */
    public function invites(): array
    {
        $rows = $this->db->rows(
            'SELECT i.coach_id, i.expires_at, COALESCE(c.uuid, a.uuid) AS uuid FROM {invites} i'
            . ' LEFT JOIN {coaches} c ON c.id = i.coach_id'
            . ' LEFT JOIN {athletes} a ON a.id = i.athlete_id'
            . ' WHERE i.expires_at > ? ORDER BY i.id',
            [now()],
        );
        return ['invites' => array_map(fn ($row) => [
            'role' => $row['coach_id'] !== null ? 'coach' : 'athlete',
            'profileId' => $row['uuid'],
            'expiresAt' => $row['expires_at'],
        ], $rows)];
    }

    /** The accounts [$user] may see, with their devices: a coach sees all. */
    public function devices(array $user): array
    {
        $users = $user['coach_id'] !== null
            ? $this->db->rows(self::USER . ' ORDER BY u.id')
            : [$user];
        $devices = [];
        $rows = $this->db->rows(
            'SELECT id, user_id, device, created_at, used_at FROM {tokens} WHERE used_at > ? ORDER BY used_at DESC',
            [now() - self::TOKEN_LIFE],
        );
        foreach ($rows as $row) {
            $devices[$row['user_id']][] = [
                'id' => $row['id'],
                'name' => $row['device'],
                'createdAt' => $row['created_at'],
                'usedAt' => $row['used_at'],
                'current' => $row['id'] === $user['token_id'],
            ];
        }
        return ['accounts' => array_map(
            fn ($account) => self::describe($account) + ['devices' => $devices[$account['id']] ?? []],
            $users,
        )];
    }

    /**
     * Signs out a device, or takes away a whole account. The person and their
     * results stay, and can be invited again.
     */
    public function revoke(array $user, Input $input): array
    {
        $isCoach = $user['coach_id'] !== null;
        if ($input->has('accountId')) {
            $id = $input->int('accountId', PHP_INT_MAX);
            // This way there is always a coach left.
            if (!$isCoach || $id === $user['id']) {
                throw new ApiError(403, 'forbidden');
            }
            $this->db->run('DELETE FROM {users} WHERE id = ?', [$id]);
        } else {
            $id = $input->int('deviceId', PHP_INT_MAX);
            $this->db->run(
                'DELETE FROM {tokens} WHERE id = ?' . ($isCoach ? '' : ' AND user_id = ?'),
                $isCoach ? [$id] : [$id, $user['id']],
            );
        }
        return [];
    }

    private function signIn(int $userId, string $device): array
    {
        $token = bin2hex(random_bytes(32));
        $this->db->insert('tokens', [
            'user_id' => $userId,
            'hash' => hash('sha256', $token),
            'device' => $device,
            'created_at' => now(),
            'used_at' => now(),
        ]);
        $user = $this->db->row(self::USER . ' WHERE u.id = ?', [$userId]);
        return ['token' => $token, 'user' => self::describe($user)];
    }

    /** There is no cron on a shared host to do this. */
    private function cleanUp(): void
    {
        $this->db->run('DELETE FROM {attempts} WHERE at <= ?', [now() - self::ATTEMPT_LIFE]);
        $this->db->run('DELETE FROM {invites} WHERE expires_at <= ?', [now()]);
        $this->db->run('DELETE FROM {tokens} WHERE used_at <= ?', [now() - self::TOKEN_LIFE]);
    }

    /**
     * Counts an attempt before it is made, so that many at once cannot get
     * around the limit. One that succeeds is deleted after.
     */
    private function countAttempt(string $ip, ?string $username): int
    {
        $id = $this->db->insert('attempts', ['ip' => $ip, 'username' => $username, 'at' => now()]);
        $count = fn (string $column, ?string $value) => $this->db->value(
            "SELECT COUNT(*) FROM {attempts} WHERE $column = ?",
            [$value],
        );
        if ($count('ip', $ip) > self::ATTEMPTS_PER_IP || $count('username', $username) > self::ATTEMPTS_PER_USERNAME) {
            // Or else trying on would never let the wait end.
            $this->db->run('DELETE FROM {attempts} WHERE id = ?', [$id]);
            throw new ApiError(429, 'too_many_attempts');
        }
        return $id;
    }

    private static function username(Input $input): string
    {
        $username = trim($input->text('username'));
        if (preg_match('/^[\p{L}\p{N}._@-]{3,50}$/Du', $username) !== 1) {
            throw new ApiError(422, 'invalid_username');
        }
        return $username;
    }

    private static function newPassword(Input $input): string
    {
        $password = $input->text('password');
        return self::isPassword($password) ? $password : throw new ApiError(422, 'invalid_password');
    }

    /** What is over 72 bytes would be ignored by bcrypt. */
    private static function isPassword(string $password): bool
    {
        return strlen($password) >= 8 && strlen($password) <= 72 && !str_contains($password, "\0");
    }

    private static function device(Input $input): string
    {
        return $input->text('device', 100);
    }

    /** A code typed in by hand may have anything between its letters. */
    private static function normalizeCode(string $code): string
    {
        $code = preg_replace('/[^0-9A-Z]/', '', strtoupper($code));
        return strtr($code, ['I' => '1', 'L' => '1', 'O' => '0']);
    }
}
