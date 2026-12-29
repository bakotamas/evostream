<?php

/** Makes the zip to install the server from: php server/build.php */

declare(strict_types=1);

require __DIR__ . '/src/bootstrap.php';

$dir = dirname(__DIR__) . '/build';
if (!is_dir($dir)) {
    mkdir($dir);
}
$path = $dir . '/evostream-server-' . EvoStream\VERSION . '.zip';

$zip = new ZipArchive();
if ($zip->open($path, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
    exit("Cannot write $path\n");
}
// Only these are needed on the host.
$files = [
    '.htaccess',
    'index.php',
    'install.php',
    'README.md',
    'src/.htaccess',
    ...array_map(
        fn ($file) => substr($file, strlen(__DIR__) + 1),
        [...glob(__DIR__ . '/src/*.php'), ...glob(__DIR__ . '/src/schema/*.sql')],
    ),
];
foreach ($files as $file) {
    $zip->addFile(__DIR__ . '/' . $file, 'evostream/' . strtr($file, '\\', '/'));
}
$zip->close();
echo realpath($path), "\n";
