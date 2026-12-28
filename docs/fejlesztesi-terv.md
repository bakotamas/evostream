# EvoStream: továbbfejlesztési terv

## Context

Az EvoStream ma egy személyes intervallum-időzítő: nincs mentés, nincsenek felhasználók, csak idő alapú részek vannak. A cél egy csapatoknak való edzéstervező és edzésvezető app: új blokktípusok, mentett tervek, edzői és versenyzői profilok, megtartott edzések eredményekkel, külön edzői és versenyzői belépés, csapatonként saját, olcsón futtatható backend.

**Eldöntött kérdések**
- Az ismétlés blokk kézzel léptethető, és ütemet is tud jelezni. Több gyakorlat egy körben: csoportosítással.
- Az első többfelhasználós kiadás Android és iOS.
- A versenyzői profilt az edző hozza létre, a versenyző meghívókóddal kapcsolódik hozzá.
- A backend klasszikus LAMP: egy kicsi, olcsó osztott tárhelyen is fusson.
- A kliens offline-first: net nélkül is teljes értékű, és a kapcsolat helyreállásakor magától szinkronizál.
- Az elsődleges kulcs mindenhol auto increment bigint. A `uuid` egy plusz azonosító, csak a szinkron hasonlítja össze.

## Adatmodell

```
WorkoutPart (sealed, a terven belüli sorszámmal azonosítva)
├─ SimpleWorkoutPart: Work, Rest, Prepare, Finish   (marad)
├─ WorkoutPartGroup { repeat, rest: Rest?, children: List<WorkoutPart> }
├─ RepetitionBlock  { name, reps, tempo: Duration?, note }
└─ TimeTrialBlock   { distanceId?, startMode: mass|handicap, defaultInterval? }

Workout        { id, name, parts }                       ← mentett edzésterv
Athlete, Coach { id, name, archived }
TrialDistance  { id, name, description?, meters?, archived }   ← pl. „Öbölkör”, 1850 m
WorkoutSession { id, workout (másolat), plannedAt, startedAt, finishedAt, status,
                 coachIds, athleteIds, note, weather, trials }
Weather        { condition, tempC, windMs, windDir }     ← kézi megadás
TrialRun       { id, partId, round, distance (másolat), startMode, defaultInterval,
                 startedAt, entries }
TrialEntry     { id, athleteIds (1..n), gap?, offsetMs, finishMs?, status }
```

- A csoport valódi fa lesz, ezért a `WorkoutPartGroupEnd` és a `Rest.onlyBetweenRounds` törlődik. A `rest` csak a körök között fut, az utolsó után nem.
- A session a terv **másolatát** tárolja, így a terv későbbi módosítása nem írja át a múltat.
- A csapathajó egyetlen `TrialEntry` több versenyzővel.
- A `TrialDistance` önálló, a csapat által közösen használt táv: lehet szabványos (500 m) vagy egy helyre jellemző kör. A futam az azonosítóját és a másolatát is őrzi, így a táv átnevezése vagy archiválása nem rontja el a régi eredményeket.
- A `gap` az előző rajtolóhoz mért időköz. Ha üres, a `defaultInterval` érvényes. Az `offsetMs` ezek összege, vagyis a tényleges rajt a futam kezdetétől.

**Táblák és kulcsok**, a kliensen (SQLite) és a szerveren (MySQL) azonos szerkezettel:

```
athletes, coaches, trial_distances, workouts, sessions   ← a szinkron egységei
session_athletes, session_coaches                        ← kapcsolótáblák
trial_runs → trial_entries → trial_entry_athletes        ← a sessionnel együtt mozognak
```

- **`id`:** auto increment bigint elsődleges kulcs minden táblában, az idegen kulcsok is erre mutatnak.
- **`uuid`:** plusz egyedi oszlop a szinkronizált sorokon, létrehozáskor kap értéket. Feltöltéskor a szerver ez alapján dönt: ha már van ilyen, frissít, ha nincs, beszúr. A letöltés ugyanígy működik a kliensen. Az app többi része nem használja.
- A terv részeinek fája JSON oszlopban marad (`workouts.parts`, `sessions.workout`), mert mindig egyben olvassuk és írjuk.

## Offline-first kliens

**Alapelv:** a felület csak a helyi adatbázisból olvas és oda ír, hálózatra soha nem vár. A szinkron a háttérben fut. Internet csak a szerverhez való első csatlakozáshoz és belépéshez kell.

**Helyi tárolás:** `drift` (SQLite) a fenti táblákkal. A szinkron öt fő tábláján további oszlopok vannak: `uuid, rev, dirty, version, base, deleted`. A `dirty` sorok adják a feltöltési sort, a `base` az utolsó közös állapot az összefésüléshez.

**Mikor szinkronizál:** a kapcsolat helyreállásakor (`connectivity_plus`, a splice_ui `ConnectivityScope`-jára kötve), az app előtérbe kerülésekor, mentés után rövid késleltetéssel, és kézi frissítésre. Hiba után növekvő várakozással újrapróbálja, mert a „van wifi” még nem jelenti, hogy a szerver elérhető. Bezárt appnál nem fut, a következő megnyitáskor pótolja.

**Hogyan:** előbb feltölt, aztán letölt, kis adagokban. A szinkron JSON-ban a hivatkozások is `uuid`-vel szerepelnek, a fogadó oldal a saját `id`-jével menti őket. A mentés sorrendje ezért: versenyzők, edzők, távok, tervek, edzések; a letöltött adagok együtt, egy tranzakcióban kerülnek be.
- **Megszakadt feltöltés:** ugyanaz a rekord újra küldhető, a `uuid` egyedisége miatt nem keletkezik belőle duplikátum.
- **Feltöltés közbeni szerkesztés:** a `version` miatt a rekord `dirty` marad, és újra sorra kerül.
- **Ütközés:** a szerver visszautasítja a régi `rev`-re épülő mentést, a kliens pedig a `base` alapján mezőnként összefésül. Ha csak az egyik oldal változtatott egy mezőt, az a változat marad. Ha mindkettő, a később szinkronizáló nyer. Az időeredmények bejegyzésenként egyesülnek, és a módosítás erősebb a törlésnél, **így mért idő nem vész el**.
- **Lejárt vagy visszavont token:** a helyi adat és a feltöltési sor megmarad, az app új belépést kér.

**Felületen:** kis állapotjelző (szinkronban / offline / „3 változás vár feltöltésre” / hiba). Kijelentkezéskor figyelmeztet, ha van még fel nem töltött adat.

**Szerver nélkül** az app helyi edzői módban használható, az adatok később feltölthetők. Kapcsolatonként külön helyi adatbázis van.

## Backend: PHP + MySQL osztott tárhelyen

Sima PHP 8.3+ és MySQL/MariaDB (PDO, InnoDB), keretrendszer és külső csomag nélkül, ebben a repóban a `server/` mappában. Nagyjából tíz végponthoz ez elég, és **a telepítés egy mappa feltöltése FTP-n**: nem kell SSH, Composer, Docker, cron vagy háttérfolyamat.

**Telepítés egy csapatnak**
1. A kiadási zip feltöltése, adatbázis létrehozása a tárhely felületén.
2. Az `install.php` megnyitása: adatbázis-adatok és az első edző fiókja. Létrehozza a táblákat és a `config.php`-t, majd zárolja magát.
3. A szerver címének megadása az appban.

Frissítés: az új fájlok feltöltése, majd az adatbázis-migrációt egy edző indítja el az appból.

**Az osztott tárhely korlátai, amelyekre előre tervezünk**

| Korlát | Megoldás |
|---|---|
| Az Apache eldobhatja az `Authorization` fejlécet | `.htaccess` szabály adja tovább, a telepítő ellenőrzi |
| A `PUT`/`DELETE` tiltva lehet, a `mod_rewrite` hiányozhat | Csak `GET` és `POST`; `index.php?r=…` címmel is működik |
| Gyakran csak egy adatbázis jár | Beállítható táblaelőtag |
| Nincs cron | A lejárt kódokat és tokeneket a belépés takarítja |
| Nincs tartós kapcsolat | A kliens kérdez, nincs valós idejű értesítés |
| Minden a webgyökér alatt van | A `config.php` és a belső mappák `.htaccess`-szel tiltva; a telepítő ellenőrzi, hogy kívülről nem érhetők el |
| Megbízhatatlan levélküldés | Nincs e-mail, a kódokat az edző adja át |

**Végpontok:** `info`, `login`, `join`, `logout`, `me`, `invites`, `devices`, `migrate`, `sync/push`, `sync/pull?since=rev`.

**Táblák:** a közös táblák `uuid, rev, deleted` oszlopokkal, továbbá `users`, `tokens`, `invites`, mind auto increment kulccsal. A `rev` a módosítások sorszáma, tranzakcióban, zárolt számlálóból jön, így párhuzamos mentésnél sem marad ki változás a letöltésből.

**Belépés**
- Az edző meghívókódot vagy QR-kódot ad (egyszer használható, 7 napig érvényes). A kód adja a szerepkört és a profilt.
- A meghívott felhasználónevet és jelszót választ (`password_hash`), új telefonon már ezzel lép be. Elfelejtett jelszóhoz az edző új kódot ad.
- Az eszköz tokent kap (`flutter_secure_storage`), a szerver csak a SHA-256 hash-ét tárolja, és eszközönként visszavonható. A sikertelen belépések száma korlátozott, a HTTPS kötelező.

**Jogosultság a szerveren:** az edző mindent olvas és ír. A versenyző csak olvas: a csapat névsorát, a távokat, és azokat az edzéseket, amelyeken részt vesz, mások egyéni idői nélkül. Ha leveszik egy edzésről, az az eszközéről is eltűnik.

**Hol fusson?** Magyar cPanel-es tárhely évi néhány ezer forinttól kapható PHP 8.4-gyel, például Teratárhely 2 700 Ft + áfa/év-től (400 MB). Szöveges adatokra ez bőven elég. **Ingyenes PHP-tárhelyet nem javaslok:** az InfinityFree például böngésző-ellenőrzést tesz a kérések elé, amelyen egy mobilapp nem jut át.

## Fázisok

Minden fázis végén kiadható, működő app van.

### 1. Alapok: splice_ui és a fa szerkezet

1. **`pubspec.yaml`**: `splice_ui` path függőségként (`../../flutter_plugins/splice_ui`), `sdk: ^3.13.0`. Kikerül a `material_color_utilities` és a nem használt `sqflite_common_ffi`. A `wakelock_plus` 1.8-ra emelendő, mert a jelenlegi `win32` 5-öt használ, a splice_ui pedig 6-ot. → *ellenőrzés: `flutter pub get`*
2. **Téma** (`lib/main.dart`): `DesignTokens.fromSeed(...).toThemeData()` világos és sötét módban, `Translator` delegate-ek, `gen-l10n` magyar és angol szöveggel. A Poppins törlődik: ma sem töltődik be, mert a `fonts:` rossz szinten van a pubspecben.
3. **Csere splice_ui-ra**, a `lib/components/` és a kiváltott `lib/utils/` fájlok törlésével:
   - `DefButton` → `Button`, `LongPressButton` → `HoldToConfirmButton`
   - `DefText`, `DefRadius`, `DefDurations` → `context.tokens`
   - `RepeatPicker` → `QuantityStepper`, `ReorderableSlotList` → `ReorderableTileList`
   - `color_extension` → `package:splice_ui/extensions.dart`. A lépték más (HCT 0–100 helyett OKLCH 0–1), ezért az árnyalatokat szemmel újra kell hangolni.
4. **`workout.dart`**: fa szerkezet, terven belüli sorszámok, JSON oda-vissza.
5. **`workout_controller.dart`**: a verem és a mutató helyett a fa előre kiterített lépéslistája (`WorkoutStep { part, path }`). A `next`, `previous`, `move`, `nextRound`, `previousRound` így indexművelet, az összidő egyszerű összeg. A szerkesztő legfeljebb 10 000 lépést enged. Ezzel megszűnik három mai hiba:
   - Az egymásba ágyazott csoportok összideje rossz, mert csak a legbelső szorzó számít.
   - Két azonos `const` részt az `indexOf` összekever.
   - Lépésváltáskor elvész a túlfutott idő, ezért az edzés lassan csúszik.
6. **Szerkesztő** (`workout_editor_screen.dart`): a widgetekben tárolt állapot helyett a modellfát szerkeszti. A csoport alján megadható a körök közti pihenő (ki, idő vagy ∞).

### 2. Ismétlés blokk

- **Szerkesztőben:** név, ismétlésszám, opcionális ütem (mp/ismétlés), megjegyzés (pl. súly).
- **Futás közben:** nagy számláló és „Kész” gomb. Ütemmel minden ismétlésnél csipog, és az utolsó után magától továbblép; „Kész”-szel ilyenkor is előbb léphető.
- **Példa:** 4 × 10 fekvenyomás 90 mp pihenővel = 4-szeres csoport `rest`-tel, benne egy blokk.

### 3. Helyi adatok, profilok, tervek, edzések

- **Tárolás:** a fenti táblák, fő táblánként egy repositoryval, már a szinkronhoz szükséges oszlopokkal, hogy az 5. fázishoz ne kelljen átalakítani.
- **Navigáció:** `AppShell`. Edző: *Edzések*, *Tervek*, *Csapat*, *Beállítások*. A gyors indítás megmarad.
- **Csapat:** versenyzők és edzők felvétele, szerkesztése, archiválása.
- **Tervek:** mentés, másolás, törlés, indítás, kiírás időpontra.
- **Távok:** a *Tervek* oldalon külön fülön: név, leírás (pl. útvonal, fordulópontok), hossz méterben; szerkesztés és archiválás.
- **Edzések:** `CalendarView` és lista. Indításkor résztvevők és edző(k) kiválasztása; jegyzet és időjárás előtte, közben és utána is megadható.
- **Mentés futás közben:** az app bezárása után az edzés folytatható.

### 4. Időmérő blokk

- **Táv:** a mentett `TrialDistance`-ek közül választható a tervben, és a futam indulása előtt is módosítható. Új táv a választóból is felvehető.
- **Rajtlista:** a résztvevőkből készül, húzással rendezhető, a versenyzők hajóba vonhatók. A következő futam az előző beosztást és időközöket ajánlja fel.
- **Indítás:** egyszerre vagy hendikeppel. Minden rajt előtt visszaszámláló hang szól.
- **Hendikep:** van egy alapértelmezett időköz, amely rajtolónként felülírható és visszaállítható. Az egyedi időköz átrendezéskor a rajtolóval együtt mozog; az elsőnél nincs szerepe. A lista minden sorban mutatja a kiszámolt rajtidőt is:

  | Rajtoló | Időköz | Rajt |
  |---|---|---|
  | Anna | – | 0:00 |
  | Bence | 30 mp (alap) | 0:30 |
  | Csaba | 30 mp (alap) | 1:00 |
  | Dóra | **2 perc (egyedi)** | 3:00 |

- **Képernyő:** nagy csempék élő idővel (várakozik, megy, beért). Érintésre megáll az adott idő, „Visszavonás” hozza vissza. Külön jelölhető a nem indult és a feladta.
- **Pontosság:** az idő monoton órából jön (`Stopwatch`), és a megállítás már az ujj lerakásakor rögzül. A rajt valós időpontja is mentődik, így újraindult app után is folytatható a mérés.
- **Eredmény:** saját idő (a hendikepes rajttól) és beérkezési sorrend. Futó mérésnél a kilépés és a továbblépés megerősítést kér, a szünet gomb le van tiltva.
- **Helye a kódban:** külön `TimeTrialController`, a `WorkoutController` csak elindítja és megvárja.

### 5. Backend és szinkron

- **`server/`:** a végpontok, a telepítő, a migrációk és a kiadási zipet készítő szkript.
- **`SyncService`:** a kliens fent leírt szinkronja és összefésülése.
- **Appban:** *Beállítások → Csapat szervere*: cím vagy QR, belépés, állapot, eszközök, meghívók, kijelentkezés.
- **Mentés:** JSON export az edzőnek az appból, a tárhely saját mentése mellé.
- **Adatvédelem:** kiskorúak adatai is lehetnek benne, ezért csak a név kötelező. EU-s tárhelyet érdemes választani.

### 6. Versenyzői felület és kiadás

- **Edzések:** kiírt és korábbi edzések, részletek, saját eredmények, offline is.
- **Fejlődés:** időmérések táv (`TrialDistance`) és hajóegység szerint csoportosítva; legjobb idő (`StatTile`), alakulás (`BarChart`), lista.
- **iOS és Android:** a splice_ui kamera-, fotó-, mikrofon- és beszédfelismerő bővítményeket is behoz, ezért az iOS `Info.plist`-be kellenek az indoklások, az Android végső engedélylistáját pedig ellenőrizni kell. iOS-hez Mac vagy felhős build és Apple fejlesztői fiók (fizetős) kell; felhős buildhez a splice_ui-t git függőségre kell váltani.

## Feltételezések, amelyeket érdemes átnézned

- Az „edzésterv” egy menthető, újra felhasználható edzés, nem többhetes ciklus.
- Az edzés jegyzetét a résztvevők is látják, ezt a felület kiírja.
- Az egyedi időközt a rajtlistán, a futam előtt adod meg, nem a tervben, mert a terv nem tartalmaz versenyzőket.
- Az időmérő táv nélkül is indítható, ilyenkor a *Fejlődés* oldalon „Táv nélkül” csoportba kerül.
- Az időmérést egy edző telefonja végzi, más eszközön nem látszik élőben.
- A versenyzők látják a csapat teljes névsorát.
- Egy fiók vagy edző, vagy versenyző. Egy telepített szerver egy csapatot szolgál ki.

## Ellenőrzés

- **Egységteszt:** kiterítés egymásba ágyazott csoportokkal és `rest`-tel, összidő, léptetés, JSON oda-vissza, időmérő hamis órával (tömeg- és hendikepes rajt, egyedi időköz, átrendezés, visszavonás, folytatás).
- **Szinkronteszt:** hamis szerverrel: beszúrás és frissítés `uuid` alapján, két eszköz egymástól független új rekordjai, hosszú offline szakasz, elveszett válasz, feltöltés közbeni szerkesztés, két edző ütköző módosítása, törlés és módosítás, visszavont token.
- **Widgetteszt:** szerkesztő, ismétlés blokk, időmérő képernyő. A `test/screenshots_test.dart` az új felülethez igazodik.
- **Szerver:** PHPUnit (csak fejlesztéshez) a gépeden lévő Laragonnal (PHP 8.5, MySQL 8.4), Dockerben PHP 8.3-mal és MariaDB-vel is: jogosultságok, lejárt és felhasznált kód, lapozott letöltés, párhuzamos feltöltés.
- **Telepítés:** a zip tiszta telepítése Laragon Apache alá, majd egy valódi osztott tárhelyre, csak FTP-vel.
- **Végponttól végpontig, két telefonnal:** meghívó → kiírt edzés → megtartás repülő módban, páros hajóval, hendikeppel, közben az app újraindítása → net vissza → magától szinkronizál → az eredmény megjelenik a versenyzőnél, mások ideje nem.
- **Minden fázis végén:** `flutter analyze`, `flutter test`, próba valódi Android telefonon.

## Kezdés

Az 1. fázissal indulok, a fázisok között megállok, hogy kipróbálhasd. A munkakönyvtárban nem commitolt módosítások vannak (wakelock, pubspec, generált fájlok); ezeket megtartom, és az elején külön commitot javaslok rájuk. Éles tárhelyre csak a jóváhagyásoddal telepítek.

## Források

[PHP támogatott verziói](https://www.php.net/supported-versions.php) (a 8.2 támogatása 2026. december 31-én lejár) · [Teratárhely árak](https://teratarhely.hu/cpanel-tarhely) · [InfinityFree böngésző-ellenőrzés](https://forum.infinityfree.com/t/php-api-requests-blocked-by-javascript-security-challenge/121461)
