<?php

// Has to run on an old PHP too, to tell that it is old.
if (PHP_VERSION_ID < 80300 || !extension_loaded('pdo_mysql')) {
    header('Content-Type: text/plain; charset=utf-8');
    exit('Az EvoStream szerverhez PHP 8.3 vagy újabb kell, pdo_mysql bővítménnyel. Ezen a tárhelyen PHP '
        . PHP_VERSION . ' fut. A verziót általában a tárhely felületén lehet átállítani.');
}

require __DIR__ . '/src/bootstrap.php';

ini_set('display_errors', '0');

header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
header('X-Frame-Options: DENY');

$configFile = __DIR__ . '/config.php';
if (is_file($configFile)) {
    http_response_code(403);
    header('Content-Type: text/plain; charset=utf-8');
    exit('Az EvoStream szerver már telepítve van.');
}

$secure = EvoStream\isSecure();
$fields = [
    'host' => ['Adatbázis-szerver', 'localhost'],
    'database' => ['Adatbázis neve', ''],
    'user' => ['Adatbázis-felhasználó', ''],
    'password' => ['Adatbázis-jelszó', ''],
    'prefix' => ['Táblaelőtag', 'evo_'],
    'coach_name' => ['Az edző neve', ''],
    'username' => ['Az edző felhasználóneve az appban', ''],
    'coach_password' => ['Az edző jelszava az appban (legalább 8 karakter)', ''],
];
$form = [];
foreach ($fields as $name => [$label, $default]) {
    $value = $_POST[$name] ?? $default;
    $form[$name] = is_string($value) ? $value : '';
}

$error = null;
$done = false;
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $secure) {
    $error = (new EvoStream\Installer($configFile))->install($form);
    $done = $error === null;
}

$h = fn (string $text) => htmlspecialchars($text, ENT_QUOTES | ENT_SUBSTITUTE);
?>
<!DOCTYPE html>
<html lang="hu">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>EvoStream telepítő</title>
<style>
:root { color-scheme: light dark; }
body { font: 16px/1.5 system-ui, sans-serif; max-width: 32rem; margin: 2rem auto; padding: 0 1rem; }
label { display: block; margin: 1rem 0; }
input { display: block; width: 100%; box-sizing: border-box; font: inherit; padding: .5rem; margin-top: .25rem; }
button { font: inherit; padding: .5rem 1.5rem; }
.error { border-left: 4px solid #d33; padding-left: .75rem; }
.ok { border-left: 4px solid #2a2; padding-left: .75rem; }
</style>
</head>
<body>
<h1>EvoStream telepítő</h1>
<?php if (!$secure) : ?>
<p class="error">A telepítéshez és az apphoz HTTPS kell. Kapcsold be a tárhely felületén a tanúsítványt
(többnyire ingyenes), majd nyisd meg ezt az oldalt <strong>https://</strong> kezdetű címmel.</p>
<?php else : ?>
<div id="checks"></div>
<?php if ($done) : ?>
<p class="ok">A szerver települt. Ezt a címet add meg az appban, majd lépj be az imént megadott
felhasználónévvel és jelszóval:</p>
<p><strong id="address"></strong></p>
<?php else : ?>
<?php if ($error !== null) : ?>
<p class="error"><?= $h($error) ?></p>
<?php endif ?>
<form method="post">
<?php foreach ($fields as $name => [$label]) : ?>
<?php $isPassword = str_contains($name, 'password') ?>
<label><?= $h($label) ?>
<input name="<?= $name ?>" type="<?= $isPassword ? 'password' : 'text' ?>"
 value="<?= $isPassword ? '' : $h($form[$name]) ?>" autocomplete="off"
 <?= in_array($name, ['password', 'prefix'], true) ? '' : 'required' ?>></label>
<?php endforeach ?>
<button>Telepítés</button>
</form>
<?php endif ?>
<script>
// These depend on the web server, so they can only be tried from outside.
const show = (ok, text) => {
  const p = document.createElement('p');
  p.className = ok ? 'ok' : 'error';
  p.textContent = text;
  document.getElementById('checks').append(p);
};
const isHidden = async (path) => [403, 404].includes((await fetch(path, {cache: 'no-store'})).status);
const check = async () => {
  const hidden = await isHidden('src/schema/1.sql') && await isHidden('config.php');
  show(hidden, hidden
    ? 'A belső fájlok kívülről nem érhetők el.'
    : 'A belső fájlok kívülről elérhetők: a .htaccess fájlok nem működnek, vagy nem kerültek fel. '
      + 'Az FTP-programban kapcsold be a rejtett fájlok megjelenítését, és töltsd fel ezeket is.');
  let passed = false;
  try {
    const info = await fetch('index.php?r=info', {headers: {Authorization: 'Bearer test'}, cache: 'no-store'});
    passed = (await info.json()).authorization;
  } catch (e) {}
  show(passed, passed
    ? 'A belépéshez szükséges fejléc átjut.'
    : 'A webszerver eldobja az Authorization fejlécet, így az app nem tud majd belépni. '
      + 'Ellenőrizd, hogy a .htaccess felkerült-e.');
};
check();
const address = document.getElementById('address');
if (address) address.textContent = location.origin + location.pathname.replace(/install\.php$/, '');
</script>
<?php endif ?>
</body>
</html>
