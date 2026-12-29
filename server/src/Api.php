<?php

declare(strict_types=1);

namespace EvoStream;

/** Answers the requests of the app. */
final class Api
{
    /** @param array<string, string>|null $config null before the installation */
    public function __construct(private readonly ?array $config)
    {
    }

    /**
     * @param array<string, mixed> $query
     * @return array{int, array<string, mixed>} the HTTP status and the body
     */
    public function handle(
        string $method,
        array $query,
        string $body,
        ?string $token,
        string $ip,
    ): array {
        try {
            $route = $query['r'] ?? '';
            if ("$method $route" === 'GET info') {
                return [200, [
                    'app' => 'evostream',
                    'version' => VERSION,
                    'api' => API,
                    'installed' => $this->config !== null,
                    // Whether the web server lets the token through.
                    'authorization' => $token !== null,
                ]];
            }
            if ($this->config === null) {
                throw new ApiError(503, 'not_installed');
            }
            return [200, $this->route("$method $route", $query, $body, $token, $ip)];
        } catch (ApiError $e) {
            return [$e->status, ['error' => $e->error, 'detail' => $e->getMessage()]];
        }
    }

    private function route(string $route, array $query, string $body, ?string $token, string $ip): array
    {
        $db = new Database($this->config);
        $accounts = new Accounts($db);
        $input = fn () => Input::parse($body);
        $user = fn () => $accounts->authenticate($token);
        $coach = function () use ($user) {
            $found = $user();
            return $found['coach_id'] !== null ? $found : throw new ApiError(403, 'forbidden');
        };

        // The files were updated, but a coach has not started the migration
        // yet. Only what leads there works until then.
        $duringUpdate = ['POST login', 'POST logout', 'GET me', 'POST migrate'];
        if (!in_array($route, $duringUpdate, true) && $db->version() < Database::latestVersion()) {
            throw new ApiError(503, 'migration_needed');
        }

        switch ($route) {
            case 'POST login':
                return $accounts->login($input(), $ip);
            case 'POST join':
                return $accounts->join($input(), $ip);
            case 'POST logout':
                return $accounts->logout($user());
            case 'GET me':
                return ['user' => Accounts::describe($user())];
            case 'GET invites':
                $coach();
                return $accounts->invites();
            case 'POST invites':
                $coach();
                return $accounts->invite($input());
            case 'GET devices':
                return $accounts->devices($user());
            case 'POST devices':
                return $accounts->revoke($user(), $input());
            case 'POST migrate':
                $coach();
                $db->migrate();
                return [];
            case 'POST sync/push':
                $coach();
                return (new Sync($db))->push($input());
            case 'GET sync/pull':
                $found = $user();
                $since = filter_var($query['since'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 0]]);
                return (new Sync($db))->pull($found, $since === false ? throw ApiError::invalid('since') : $since);
            default:
                throw new ApiError(404, 'not_found');
        }
    }
}
