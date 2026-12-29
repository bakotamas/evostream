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
  String get timeTrial => 'Time trial';

  @override
  String get distance => 'Distance';

  @override
  String get startMode => 'Start';

  @override
  String get massStart => 'All at once';

  @override
  String get handicapStart => 'Handicap';

  @override
  String get defaultInterval => 'Default gap';

  @override
  String get customGap => 'Custom gap';

  @override
  String gapDefault(String gap) {
    return 'Gap: $gap (default)';
  }

  @override
  String gapCustom(String gap) {
    return 'Gap: $gap (custom)';
  }

  @override
  String get resetGap => 'Back to the default gap';

  @override
  String get joinBoat => 'Same boat with…';

  @override
  String get splitBoat => 'Split the boat';

  @override
  String get noStarters => 'No athletes to time';

  @override
  String get noStartersHint => 'Pick them in the session details.';

  @override
  String get startsIn => 'Starts in';

  @override
  String get didNotStart => 'Did not start';

  @override
  String get didNotFinish => 'Did not finish';

  @override
  String get undo => 'Undo';

  @override
  String get restartTrial => 'Start over';

  @override
  String get restartTrialTitle => 'Start the time trial over?';

  @override
  String get restartTrialMessage => 'The times so far are lost.';

  @override
  String get leaveTrialTitle => 'Leave the running time trial?';

  @override
  String get leaveTrialMessage =>
      'The clock keeps going, you can come back to it.';

  @override
  String get exitTrialMessage =>
      'The time trial is still running. If you continue later, the clock keeps going meanwhile. If you finish, those who have not arrived get no time.';

  @override
  String get leave => 'Leave';

  @override
  String get results => 'Results';

  @override
  String get noTime => 'No time';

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

  @override
  String get sessions => 'Sessions';

  @override
  String get plans => 'Plans';

  @override
  String get team => 'Team';

  @override
  String get list => 'List';

  @override
  String get calendar => 'Calendar';

  @override
  String get schedule => 'Schedule';

  @override
  String get noSessions => 'No sessions yet';

  @override
  String get noSessionsHint => 'Start or schedule one from a plan.';

  @override
  String get noSessionsHintAthlete =>
      'The sessions you take part in show up here.';

  @override
  String get running => 'In progress';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get continueWorkout => 'Continue';

  @override
  String athleteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count athletes',
      one: '1 athlete',
    );
    return '$_temp0';
  }

  @override
  String get choosePlan => 'Choose a plan';

  @override
  String get noPlans => 'No plans yet';

  @override
  String get noPlansHint =>
      'A plan can be started or scheduled any number of times.';

  @override
  String get newPlan => 'New plan';

  @override
  String get editPlan => 'Edit plan';

  @override
  String get name => 'Name';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get copy => 'Copy';

  @override
  String copyOf(String name) {
    return '$name (copy)';
  }

  @override
  String get delete => 'Delete';

  @override
  String get deletePlan => 'Delete the plan?';

  @override
  String get deletePlanMessage => 'The sessions made from it stay.';

  @override
  String get more => 'More';

  @override
  String get progress => 'Progress';

  @override
  String get noResults => 'No times yet';

  @override
  String get noResultsHint =>
      'After the time trials you can follow your progress here.';

  @override
  String get bestTime => 'Best time';

  @override
  String get withoutDistance => 'No distance';

  @override
  String get ownResults => 'My results';

  @override
  String get workout => 'The workout';

  @override
  String get distances => 'Distances';

  @override
  String get noDistances => 'No distances yet';

  @override
  String get newDistance => 'New distance';

  @override
  String get editDistance => 'Edit distance';

  @override
  String get distanceDescription =>
      'Description, such as the route and the turns';

  @override
  String get length => 'Length';

  @override
  String get athletes => 'Athletes';

  @override
  String get noAthletes => 'No athletes yet';

  @override
  String get newAthlete => 'New athlete';

  @override
  String get coaches => 'Coaches';

  @override
  String get noCoaches => 'No coaches yet';

  @override
  String get newCoach => 'New coach';

  @override
  String get addOnTeamPage => 'You can add them on the Team page.';

  @override
  String get rename => 'Rename';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get archived => 'Archived';

  @override
  String get discardChanges => 'Discard the changes?';

  @override
  String get discard => 'Discard';

  @override
  String get sessionDetails => 'Session details';

  @override
  String get plannedAt => 'Date and time';

  @override
  String get note => 'Note';

  @override
  String get noteHelper => 'The athletes taking part can see it too.';

  @override
  String get deleteSession => 'Delete the session?';

  @override
  String get deleteSessionMessage =>
      'Its note, weather and times are lost too.';

  @override
  String get finishWorkout => 'Finish';

  @override
  String get continueLater => 'Continue later';

  @override
  String get exitSessionMessage =>
      'If you continue later, the session stays among those in progress.';

  @override
  String get weather => 'Weather';

  @override
  String get notSet => 'Not set';

  @override
  String get weatherCondition => 'Conditions';

  @override
  String get temperature => 'Temperature';

  @override
  String get wind => 'Wind';

  @override
  String get windDirection => 'Wind from';

  @override
  String get sunny => 'Sunny';

  @override
  String get partlyCloudy => 'Partly cloudy';

  @override
  String get cloudy => 'Cloudy';

  @override
  String get fog => 'Fog';

  @override
  String get rain => 'Rain';

  @override
  String get storm => 'Storm';

  @override
  String get snow => 'Snow';

  @override
  String get north => 'North';

  @override
  String get northEast => 'North-east';

  @override
  String get east => 'East';

  @override
  String get southEast => 'South-east';

  @override
  String get south => 'South';

  @override
  String get southWest => 'South-west';

  @override
  String get west => 'West';

  @override
  String get northWest => 'North-west';

  @override
  String get settings => 'Settings';

  @override
  String get data => 'Data';

  @override
  String get export => 'Save to a file';

  @override
  String get exportHint => 'Everything on this device, in one JSON file.';

  @override
  String get exported => 'The file is saved.';

  @override
  String get teamServer => 'Team server';

  @override
  String get joinTeam => 'Join a team';

  @override
  String get joinTeamHint =>
      'The coaches plan together, the athletes see their sessions and results.';

  @override
  String get join => 'Join';

  @override
  String get scanInvite => 'Scan an invite';

  @override
  String get noCamera => 'The camera cannot be used';

  @override
  String get noCameraHint =>
      'Allow it in the settings of the phone, or type in the address and the code.';

  @override
  String get serverAddress => 'Address of the server';

  @override
  String get serverAddressInvalid => 'This is not an address.';

  @override
  String get haveAccount => 'I have an account';

  @override
  String get haveCode => 'I have a code';

  @override
  String get inviteCode => 'Invite code';

  @override
  String get username => 'Username';

  @override
  String get chooseUsername => 'Choose a username';

  @override
  String get password => 'Password';

  @override
  String get choosePassword => 'Choose a password';

  @override
  String get passwordHelper => 'At least 8 characters.';

  @override
  String get forgottenPassword =>
      'Forgotten password? A coach can give you a new invite code.';

  @override
  String get logIn => 'Log in';

  @override
  String get logInAgain => 'Log in again';

  @override
  String get uploadDataTitle => 'Upload what you have so far?';

  @override
  String get uploadDataMessage =>
      'There are people, plans or sessions on this device. They can become part of the team, or stay apart: then you find them here again once you log out.';

  @override
  String get dataKeptApartTitle => 'What you have so far stays apart';

  @override
  String get dataKeptApartMessage =>
      'As an athlete you can only read the data of the team. What was on this device does not go to the team, and you find it here again once you log out.';

  @override
  String get gotIt => 'OK';

  @override
  String get keepApart => 'Keep apart';

  @override
  String get upload => 'Upload';

  @override
  String get synced => 'In sync';

  @override
  String get syncing => 'Syncing…';

  @override
  String get syncNow => 'Sync now';

  @override
  String get offline => 'Offline';

  @override
  String changesWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes to upload',
      one: '1 change to upload',
    );
    return '$_temp0';
  }

  @override
  String get updateServer => 'Update';

  @override
  String get accounts => 'Accounts and devices';

  @override
  String get coach => 'Coach';

  @override
  String get athlete => 'Athlete';

  @override
  String get thisDevice => 'This device';

  @override
  String lastUsed(String date) {
    return 'Last used: $date';
  }

  @override
  String get signOutDevice => 'Sign out';

  @override
  String get signOutDeviceTitle => 'Sign out this device?';

  @override
  String get signOutDeviceMessage =>
      'It has to log in again to sync. What it has not uploaded yet stays on it.';

  @override
  String get removeAccount => 'Remove account';

  @override
  String removeAccountTitle(String name) {
    return 'Remove the account of $name?';
  }

  @override
  String get removeAccountMessage =>
      'They cannot log in any more. Their results stay, and you can invite them again.';

  @override
  String get openInvites => 'Open invites';

  @override
  String get invite => 'Invite to the app';

  @override
  String inviteTitle(String name) {
    return 'Invite for $name';
  }

  @override
  String get inviteMessage =>
      'Scan it in the app under Settings, or send the link. It can be used once, and also resets a forgotten password.';

  @override
  String validUntil(String date) {
    return 'Valid until $date';
  }

  @override
  String get copyInvite => 'Copy the link';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutTitle => 'Log out of the team?';

  @override
  String get logOutMessage =>
      'The data of the team is removed from this device, but stays on the server.';

  @override
  String logOutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are not uploaded yet, and will be lost.',
      one: '1 change is not uploaded yet, and will be lost.',
    );
    return '$_temp0';
  }

  @override
  String get errorUnreachable => 'The server cannot be reached.';

  @override
  String get errorNotAServer => 'There is no EvoStream server at this address.';

  @override
  String get errorAppTooOld =>
      'The server needs a different version of the app.';

  @override
  String get errorNoAuthorization =>
      'The web server drops the header needed to log in. See the description of the server.';

  @override
  String get errorUnauthorized => 'You have to log in again.';

  @override
  String get errorMigrationNeeded =>
      'The server was updated. Its database has to be updated too.';

  @override
  String get errorRejected =>
      'The server did not take some of the changes. They stay on this device.';

  @override
  String get errorHttpsRequired => 'The server can only be used over HTTPS.';

  @override
  String get errorWrongCredentials => 'Wrong username or password.';

  @override
  String get errorWrongCode => 'This code is wrong, used or expired.';

  @override
  String get errorUsernameTaken => 'This username is taken.';

  @override
  String get errorInvalidUsername =>
      'The username has to be 3 to 50 characters: letters, digits, and . _ - @.';

  @override
  String get errorInvalidPassword =>
      'The password has to be at least 8 characters, and not too long.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Try again in 15 minutes.';

  @override
  String get errorServer => 'Something went wrong on the server.';

  @override
  String get errorOtherPerson =>
      'This is the account of someone else. Log out first to change accounts.';
}
