<?php

declare(strict_types=1);

namespace EvoStream;

/** Creates the tables, the first coach and the config file. */
final class Installer
{
    public function __construct(private readonly string $configFile)
    {
    }

    /**
     * Gives what went wrong, null when it is done.
     *
     * @param array<string, string> $form
     */
    public function install(array $form): ?string
    {
        $config = [
            'host' => trim($form['host']),
            'database' => trim($form['database']),
            'user' => trim($form['user']),
            'password' => $form['password'],
            'prefix' => trim($form['prefix']),
        ];
        if (preg_match('/^[a-z0-9_]{0,20}$/D', $config['prefix']) !== 1) {
            return 'A táblaelőtag csak angol kisbetűből, számból és aláhúzásból állhat, legfeljebb 20 karakter.';
        }
        $name = trim($form['coach_name']);
        if ($name === '' || preg_match('//u', $name) !== 1) {
            return 'Add meg az edző nevét.';
        }

        try {
            $db = new Database($config);
        } catch (\PDOException $e) {
            return 'Nem sikerült csatlakozni az adatbázishoz: ' . $e->getMessage();
        }
        try {
            $db->migrate();
            if ($db->value('SELECT COUNT(*) FROM {users}') > 0) {
                return 'Ezzel a táblaelőtaggal már van telepített EvoStream ebben az adatbázisban. Adj meg másikat.';
            }
            $coach = new Input((object) [
                'username' => $form['username'],
                'password' => $form['coach_password'],
            ]);
            $db->transaction(function () use ($db, $name, $coach, $config) {
                (new Accounts($db))->createFirstCoach($name, $coach);
                // Within the transaction, so that it can be tried again if
                // the file cannot be written.
                $this->writeConfig($config);
            });
        } catch (ApiError $e) {
            return match ($e->error) {
                'invalid_username' => 'A felhasználónév 3–50 karakter: betű, szám, pont, kötőjel, aláhúzás és @ lehet benne.',
                'invalid_password' => 'Az edző jelszava legalább 8 karakter, legfeljebb 72 bájt legyen.',
                default => $e->error,
            };
        } catch (\Exception $e) {
            return 'Nem sikerült a telepítés: ' . $e->getMessage();
        }
        return null;
    }

    private function writeConfig(array $config): void
    {
        $code = "<?php\n\nreturn " . var_export($config, true) . ";\n";
        // Fails when the file is there already.
        $file = @fopen($this->configFile, 'x');
        if ($file === false || fwrite($file, $code) !== strlen($code) || !fclose($file)) {
            throw new \RuntimeException('a config.php nem írható. Adj írási jogot a mappára.');
        }
    }
}
