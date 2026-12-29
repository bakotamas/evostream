# EvoStream szerver

Egy csapat edzéseit szinkronizálja az EvoStream appok között. Egy olcsó osztott tárhelyen is fut.

**Kell hozzá:** Apache (vagy LiteSpeed), PHP 8.3 vagy újabb `pdo_mysql` bővítménnyel, MySQL vagy MariaDB, HTTPS.

## Telepítés

1. A tárhely felületén hozz létre egy adatbázist és hozzá egy felhasználót.
2. Töltsd fel az `evostream` mappát FTP-n. A `.htaccess` fájlok is kellenek: ha nem látod őket, kapcsold be az FTP-programban a rejtett fájlok megjelenítését.
3. Nyisd meg böngészőben: `https://a-te-címed.hu/evostream/install.php`. Add meg az adatbázis adatait és az első edző felhasználónevét, jelszavát.
4. Az oldal ellenőrzi a webszervert, a végén pedig kiírja a címet, amelyet az appban kell megadni.

A telepítő ezután nem indítható újra, amíg a `config.php` megvan.

## Frissítés

Töltsd fel az új fájlokat a régiek helyére. A `config.php` nincs a csomagban, így megmarad. Ezután egy edzőnek el kell indítania a frissítést az appból.

## Mentés

Az adatbázist mentsd, és mellé a `config.php`-t. Ez az adatbázis jelszavát tartalmazza, ezért ne oszd meg.

---

## Fejlesztőknek

```
php server/build.php              # a kiadási zip: build/evostream-server-<verzió>.zip
cd server
composer install                  # csak a tesztekhez
php vendor/bin/phpunit            # a Laragon MySQL-jével
```

A tesztek az `evostream_test` adatbázist használják, és kiürítik. Másik szerverhez a `DB_HOST`, `DB_USER`, `DB_PASSWORD` és `DB_DATABASE` környezeti változó adható meg.

A táblák változásához új `src/schema/<sorszám>.sql` fájl kell. A belépésnek és a `migrate` végpontnak a régi táblákkal is működnie kell.

### Kérések

Minden kérés az `index.php?r=<végpont>` címre megy, JSON törzzsel. A token az `Authorization: Bearer …` fejlécben van. Az időpontok ezredmásodpercek 1970 óta.

| Kérés | Ki | Törzs vagy paraméter | Válasz |
|---|---|---|---|
| `GET info` | bárki | | `app, version, api, installed, authorization` |
| `POST login` | bárki | `username, password, device` | `token, user` |
| `POST join` | bárki | `code, username, password, device` | `token, user` |
| `POST logout` | belépett | | |
| `GET me` | belépett | | `user: {id, username, role, profileId, name}` |
| `GET invites` | edző | | `invites: [{role, profileId, expiresAt}]` |
| `POST invites` | edző | `role, profileId` | `code, expiresAt` |
| `GET devices` | belépett | | `accounts: [{…user, devices: [{id, name, createdAt, usedAt, current}]}]` |
| `POST devices` | belépett | `deviceId`, vagy edzőként `accountId` | |
| `POST migrate` | edző | | |
| `POST sync/push` | edző | `records` (legfeljebb 100) | `results` |
| `GET sync/pull` | belépett | `since` | `records, rev, more` |

Hiba esetén a válasz `{error, detail}`:

| Állapot | `error` |
|---|---|
| 400 | `bad_request` |
| 401 | `unauthorized`, `wrong_credentials` |
| 403 | `forbidden`, `wrong_code`, `https_required` |
| 404 | `not_found`, `unknown_profile` |
| 409 | `username_taken` |
| 422 | `invalid`, `invalid_username`, `invalid_password` |
| 429 | `too_many_attempts` |
| 500 | `server_error` |
| 503 | `not_installed`, `migration_needed`, `busy` |

### Szinkron

Egy rekord: `{type, uuid, rev, deleted, data}`. A `type` sorrendje a feltöltésé is, mert egy rekord csak már feltöltöttre hivatkozhat: `athletes`, `coaches`, `trial_distances`, `workouts`, `sessions`. A `data` mezői az app modelljeit követik, minden hivatkozás `uuid` (a terv részeinek JSON-jában lévő `distanceId` is, ezt a szerver nem ellenőrzi). Törölt rekordnál a `data` `null`.

Feltöltéskor a `rev` az, amelyikre a módosítás épül, új rekordnál `null`. A `results` ugyanabban a sorrendben mondja meg, mi lett a rekordokkal:

- `{rev}`: elmentve, ez az új `rev`. Ha ugyanez a tartalom már megvolt, a meglévő `rev`. Soha fel nem töltött rekord törlésénél `null`.
- `{conflict}`: a rekord közben megváltozott, ez a mostani állapota. Összefésülés után ennek a `rev`-jével kell újra elküldeni.
- `{error, detail}`: hibás rekord (`invalid`) vagy ismeretlen hivatkozás (`unknown_reference`). A többit nem akadályozza.

Letöltéskor addig kell kérni, amíg `more` igaz, mindig az előző válasz `rev`-jétől. Egy rekord hivatkozhat olyanra, amely csak későbbi lapon jön, ezért a lapokat együtt kell menteni.

A versenyző nem kap terveket, a saját edzéseiben pedig csak azokat a rajtolókat látja, amelyekben benne van. Más edzést töröltként kap meg, mert lehet, hogy korábban részt vett rajta.
