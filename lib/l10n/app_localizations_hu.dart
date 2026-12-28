// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get quickStart => 'Gyors indítás';

  @override
  String get newWorkout => 'Új edzés';

  @override
  String get start => 'Indítás';

  @override
  String get cancel => 'Mégse';

  @override
  String get add => 'Hozzáadás';

  @override
  String get remove => 'Eltávolítás';

  @override
  String get work => 'Munka';

  @override
  String get rest => 'Pihenő';

  @override
  String get prepare => 'Felkészülés';

  @override
  String get finish => 'Vége';

  @override
  String get group => 'Csoport';

  @override
  String get repetitions => 'Ismétlések';

  @override
  String get exerciseName => 'Gyakorlat';

  @override
  String get exerciseNote => 'Megjegyzés, például a súly';

  @override
  String get reps => 'Ismétlésszám';

  @override
  String get tempo => 'Csipogás ismétlésenként';

  @override
  String get secondsPerRep => 'Másodperc ismétlésenként';

  @override
  String tempoValue(int seconds) {
    return '$seconds mp / ismétlés';
  }

  @override
  String get timeTrial => 'Időmérő';

  @override
  String get distance => 'Táv';

  @override
  String get startMode => 'Rajt';

  @override
  String get massStart => 'Egyszerre';

  @override
  String get handicapStart => 'Hendikep';

  @override
  String get defaultInterval => 'Alap időköz';

  @override
  String get customGap => 'Egyedi időköz';

  @override
  String gapDefault(String gap) {
    return 'Időköz: $gap (alap)';
  }

  @override
  String gapCustom(String gap) {
    return 'Időköz: $gap (egyedi)';
  }

  @override
  String get resetGap => 'Vissza az alap időközre';

  @override
  String get joinBoat => 'Közös hajóba…';

  @override
  String get splitBoat => 'Hajó szétbontása';

  @override
  String get noStarters => 'Nincs kit mérni';

  @override
  String get noStartersHint => 'Az edzés adatainál választhatsz résztvevőket.';

  @override
  String get startsIn => 'Rajtig';

  @override
  String get didNotStart => 'Nem indult';

  @override
  String get didNotFinish => 'Feladta';

  @override
  String get undo => 'Visszavonás';

  @override
  String get restartTrial => 'Újrakezdés';

  @override
  String get restartTrialTitle => 'Újrakezded az időmérést?';

  @override
  String get restartTrialMessage => 'Az eddigi idők elvesznek.';

  @override
  String get leaveTrialTitle => 'Továbblépsz a futó mérésről?';

  @override
  String get leaveTrialMessage => 'Az óra tovább megy, visszaléphetsz hozzá.';

  @override
  String get exitTrialMessage =>
      'Az időmérés még tart. Ha később folytatod, az óra közben is megy. Ha befejezed, aki még nem ért be, nem kap időt.';

  @override
  String get leave => 'Továbblépés';

  @override
  String get results => 'Eredmények';

  @override
  String get noTime => 'Nincs idő';

  @override
  String get done => 'Kész';

  @override
  String get restBetweenRounds => 'Pihenő a körök között';

  @override
  String get indeterminate => 'Továbblépésig';

  @override
  String get rounds => 'Körök';

  @override
  String get tooLongTitle => 'Túl hosszú az edzés';

  @override
  String tooLongMessage(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'Az ismétlésekkel együtt $countString lépésből áll, legfeljebb $maxString lehet.';
  }

  @override
  String get decrease => '10 másodperccel kevesebb';

  @override
  String get increase => '10 másodperccel több';

  @override
  String get minutes => 'Perc';

  @override
  String get seconds => 'Másodperc';

  @override
  String get paused => 'Szünet';

  @override
  String get play => 'Folytatás';

  @override
  String get pause => 'Szünet';

  @override
  String get previous => 'Előző';

  @override
  String get next => 'Következő';

  @override
  String get exit => 'Kilépés';

  @override
  String get exitWorkout => 'Kilépés az edzésből';

  @override
  String get exitWorkoutMessage => 'Biztosan kilépsz?';

  @override
  String get workoutParts => 'Az edzés részei';

  @override
  String get previousRound => 'Előző kör';

  @override
  String get nextRound => 'Következő kör';

  @override
  String get sessions => 'Edzések';

  @override
  String get plans => 'Tervek';

  @override
  String get team => 'Csapat';

  @override
  String get list => 'Lista';

  @override
  String get calendar => 'Naptár';

  @override
  String get schedule => 'Kiírás';

  @override
  String get noSessions => 'Még nincs edzés';

  @override
  String get noSessionsHint => 'Tervből indíthatsz vagy írhatsz ki egyet.';

  @override
  String get running => 'Folyamatban';

  @override
  String get upcoming => 'Közelgő';

  @override
  String get past => 'Korábbi';

  @override
  String get continueWorkout => 'Folytatás';

  @override
  String athleteCount(int count) {
    return '$count versenyző';
  }

  @override
  String get choosePlan => 'Válassz tervet';

  @override
  String get noPlans => 'Még nincs terv';

  @override
  String get noPlansHint =>
      'Egy tervet bármennyiszer elindíthatsz vagy kiírhatsz.';

  @override
  String get newPlan => 'Új terv';

  @override
  String get editPlan => 'Terv szerkesztése';

  @override
  String get name => 'Név';

  @override
  String get save => 'Mentés';

  @override
  String get edit => 'Szerkesztés';

  @override
  String get copy => 'Másolás';

  @override
  String copyOf(String name) {
    return '$name (másolat)';
  }

  @override
  String get delete => 'Törlés';

  @override
  String get deletePlan => 'Törlöd a tervet?';

  @override
  String get deletePlanMessage => 'A belőle készült edzések megmaradnak.';

  @override
  String get more => 'Továbbiak';

  @override
  String get distances => 'Távok';

  @override
  String get noDistances => 'Még nincs táv';

  @override
  String get newDistance => 'Új táv';

  @override
  String get editDistance => 'Táv szerkesztése';

  @override
  String get distanceDescription => 'Leírás, például útvonal, fordulópontok';

  @override
  String get length => 'Hossz';

  @override
  String get athletes => 'Versenyzők';

  @override
  String get noAthletes => 'Még nincs versenyző';

  @override
  String get newAthlete => 'Új versenyző';

  @override
  String get coaches => 'Edzők';

  @override
  String get noCoaches => 'Még nincs edző';

  @override
  String get newCoach => 'Új edző';

  @override
  String get addOnTeamPage => 'A Csapat oldalon vehetsz fel.';

  @override
  String get rename => 'Átnevezés';

  @override
  String get archive => 'Archiválás';

  @override
  String get restore => 'Visszaállítás';

  @override
  String get archived => 'Archivált';

  @override
  String get discardChanges => 'Elveted a módosításokat?';

  @override
  String get discard => 'Elvetés';

  @override
  String get sessionDetails => 'Az edzés adatai';

  @override
  String get plannedAt => 'Időpont';

  @override
  String get note => 'Jegyzet';

  @override
  String get noteHelper => 'A résztvevő versenyzők is látják.';

  @override
  String get deleteSession => 'Törlöd az edzést?';

  @override
  String get deleteSessionMessage =>
      'A jegyzet, az időjárás és az időeredmények is elvesznek.';

  @override
  String get finishWorkout => 'Befejezés';

  @override
  String get continueLater => 'Később folytatom';

  @override
  String get exitSessionMessage =>
      'Ha később folytatod, az edzés a folyamatban lévők között marad.';

  @override
  String get weather => 'Időjárás';

  @override
  String get notSet => 'Nincs megadva';

  @override
  String get weatherCondition => 'Jelleg';

  @override
  String get temperature => 'Hőmérséklet';

  @override
  String get wind => 'Szél';

  @override
  String get windDirection => 'Szélirány';

  @override
  String get sunny => 'Napos';

  @override
  String get partlyCloudy => 'Részben felhős';

  @override
  String get cloudy => 'Felhős';

  @override
  String get fog => 'Ködös';

  @override
  String get rain => 'Esős';

  @override
  String get storm => 'Viharos';

  @override
  String get snow => 'Havas';

  @override
  String get north => 'Északi';

  @override
  String get northEast => 'Északkeleti';

  @override
  String get east => 'Keleti';

  @override
  String get southEast => 'Délkeleti';

  @override
  String get south => 'Déli';

  @override
  String get southWest => 'Délnyugati';

  @override
  String get west => 'Nyugati';

  @override
  String get northWest => 'Északnyugati';
}
