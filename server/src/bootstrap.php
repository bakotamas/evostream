<?php

declare(strict_types=1);

namespace EvoStream;

/** The version of the release. */
const VERSION = '1.0.0';

/** Goes up when an older app could not talk to the server any more. */
const API = 1;

const JSON = JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES
    | JSON_PRESERVE_ZERO_FRACTION | JSON_THROW_ON_ERROR;

/** Milliseconds since the epoch, as every time is stored. */
function now(): int
{
    return (int) (microtime(true) * 1000);
}

require_once __DIR__ . '/https.php';
require_once __DIR__ . '/ApiError.php';
require_once __DIR__ . '/Input.php';
require_once __DIR__ . '/Database.php';
require_once __DIR__ . '/Accounts.php';
require_once __DIR__ . '/Sync.php';
require_once __DIR__ . '/Api.php';
require_once __DIR__ . '/Installer.php';
