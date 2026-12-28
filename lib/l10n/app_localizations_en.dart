// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get quickStart => 'Quick start';

  @override
  String get customWorkout => 'Custom workout';

  @override
  String get create => 'Create';

  @override
  String get newWorkout => 'New workout';

  @override
  String get start => 'Start';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get work => 'Work';

  @override
  String get rest => 'Rest';

  @override
  String get prepare => 'Prepare';

  @override
  String get finish => 'Finish';

  @override
  String get group => 'Group';

  @override
  String get repetitions => 'Repetitions';

  @override
  String get exerciseName => 'Exercise';

  @override
  String get exerciseNote => 'Note, such as the weight';

  @override
  String get reps => 'Reps';

  @override
  String get tempo => 'Beep for each rep';

  @override
  String get secondsPerRep => 'Seconds per rep';

  @override
  String tempoValue(int seconds) {
    return '$seconds s / rep';
  }

  @override
  String get done => 'Done';

  @override
  String get restBetweenRounds => 'Rest between rounds';

  @override
  String get indeterminate => 'Until you move on';

  @override
  String get rounds => 'Rounds';

  @override
  String get tooLongTitle => 'The workout is too long';

  @override
  String tooLongMessage(int count, int max) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat maxNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String maxString = maxNumberFormat.format(max);

    return 'With all the repeats it has $countString steps, at most $maxString are allowed.';
  }

  @override
  String get decrease => '10 seconds less';

  @override
  String get increase => '10 seconds more';

  @override
  String get minutes => 'Minutes';

  @override
  String get seconds => 'Seconds';

  @override
  String get paused => 'Paused';

  @override
  String get play => 'Resume';

  @override
  String get pause => 'Pause';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get exit => 'Exit';

  @override
  String get exitWorkout => 'Exit workout';

  @override
  String get exitWorkoutMessage => 'Are you sure?';

  @override
  String get workoutParts => 'Workout parts';

  @override
  String get previousRound => 'Previous round';

  @override
  String get nextRound => 'Next round';
}
