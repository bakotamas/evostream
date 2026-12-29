<?php

declare(strict_types=1);

namespace EvoStream\Tests;

use EvoStream\Api;
use EvoStream\Installer;

final class InstallerTest extends ServerTestCase
{
    private string $file;

    protected function setUp(): void
    {
        self::emptyDatabase();
        $this->file = sys_get_temp_dir() . '/evostream-' . bin2hex(random_bytes(8)) . '.php';
    }

    protected function tearDown(): void
    {
        if (is_file($this->file)) {
            unlink($this->file);
        }
    }

    private static function form(array $values = []): array
    {
        return $values + self::config() + [
            'coach_name' => 'Edző Éva',
            'username' => 'edzo',
            'coach_password' => self::PASSWORD,
        ];
    }

    public function testInstall(): void
    {
        $installer = new Installer($this->file);
        self::assertStringContainsString('csatlakozni', $installer->install(self::form(['password' => 'rossz'])));
        self::assertStringContainsString('jelszava', $installer->install(self::form(['coach_password' => 'x'])));
        self::assertStringContainsString('előtag', $installer->install(self::form(['prefix' => 'a-b'])));
        self::assertFileDoesNotExist($this->file);

        self::assertNull($installer->install(self::form()));
        self::assertSame(self::config(), require $this->file);
        $this->ok('POST', 'login', self::credentials('edzo'));

        self::assertStringContainsString('már van', $installer->install(self::form()));
    }

    public function testNothingIsLeftBehindWhenTheConfigCannotBeWritten(): void
    {
        $missing = new Installer($this->file . '/config.php');
        self::assertStringContainsString('config.php', $missing->install(self::form()));
        self::assertNull((new Installer($this->file))->install(self::form()));
    }

    public function testBeforeTheInstallation(): void
    {
        $api = new Api(null);
        self::assertFalse($api->handle('GET', ['r' => 'info'], '', null, '10.0.0.1')[1]['installed']);
        self::assertSame(503, $api->handle('GET', ['r' => 'me'], '', null, '10.0.0.1')[0]);
    }
}
