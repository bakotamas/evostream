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
  String get customWorkout => 'Egyéni edzés';

  @override
  String get create => 'Összeállítás';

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
}
