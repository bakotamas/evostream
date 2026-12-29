<?php

declare(strict_types=1);

namespace EvoStream;

/**
 * Whether passwords and tokens may be sent to the server. Without HTTPS only
 * on the local network, to try it out.
 */
function isSecure(): bool
{
    $https = strtolower($_SERVER['HTTPS'] ?? '');
    // Set where HTTPS ends at a proxy of the host.
    $forwarded = strtolower($_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '');
    if (($https !== '' && $https !== 'off') || $forwarded === 'https') {
        return true;
    }
    $host = parse_url('http://' . ($_SERVER['HTTP_HOST'] ?? ''), PHP_URL_HOST);
    return $host === 'localhost' || (
        filter_var($host, FILTER_VALIDATE_IP) !== false
        && filter_var($host, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE) === false
    );
}
