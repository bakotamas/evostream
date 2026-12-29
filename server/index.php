<?php

/** Every request of the app comes here, as index.php?r=... */

declare(strict_types=1);

namespace EvoStream;

require __DIR__ . '/src/bootstrap.php';

// Errors go to the log of the host, never to the answer.
ini_set('display_errors', '0');
// Nor do passwords go to the log, as the arguments of a call.
ini_set('zend.exception_ignore_args', '1');

$config = __DIR__ . '/config.php';
// Some hosts give the header under the second name.
$authorization = $_SERVER['HTTP_AUTHORIZATION'] ?? $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
$token = preg_match('/^Bearer (\S+)$/Di', $authorization, $match) === 1 ? $match[1] : null;

try {
    [$status, $body] = isSecure()
        ? (new Api(is_file($config) ? require $config : null))->handle(
            $_SERVER['REQUEST_METHOD'],
            $_GET,
            file_get_contents('php://input'),
            $token,
            $_SERVER['REMOTE_ADDR'],
        )
        : [403, ['error' => 'https_required', 'detail' => '']];
    $json = json_encode((object) $body, JSON);
} catch (\Throwable $e) {
    error_log((string) $e);
    $status = 500;
    $json = '{"error":"server_error","detail":""}';
}

http_response_code($status);
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
echo $json;
