import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hu'),
  ];

  /// No description provided for @quickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick start'**
  String get quickStart;

  /// No description provided for @newWorkout.
  ///
  /// In en, this message translates to:
  /// **'New workout'**
  String get newWorkout;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @rest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get rest;

  /// No description provided for @prepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare'**
  String get prepare;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @repetitions.
  ///
  /// In en, this message translates to:
  /// **'Repetitions'**
  String get repetitions;

  /// No description provided for @exerciseName.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exerciseName;

  /// No description provided for @exerciseNote.
  ///
  /// In en, this message translates to:
  /// **'Note, such as the weight'**
  String get exerciseNote;

  /// No description provided for @reps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @tempo.
  ///
  /// In en, this message translates to:
  /// **'Beep for each rep'**
  String get tempo;

  /// No description provided for @secondsPerRep.
  ///
  /// In en, this message translates to:
  /// **'Seconds per rep'**
  String get secondsPerRep;

  /// No description provided for @tempoValue.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s / rep'**
  String tempoValue(int seconds);

  /// No description provided for @timeTrial.
  ///
  /// In en, this message translates to:
  /// **'Time trial'**
  String get timeTrial;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @startMode.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startMode;

  /// No description provided for @massStart.
  ///
  /// In en, this message translates to:
  /// **'All at once'**
  String get massStart;

  /// No description provided for @handicapStart.
  ///
  /// In en, this message translates to:
  /// **'Handicap'**
  String get handicapStart;

  /// No description provided for @defaultInterval.
  ///
  /// In en, this message translates to:
  /// **'Default gap'**
  String get defaultInterval;

  /// No description provided for @customGap.
  ///
  /// In en, this message translates to:
  /// **'Custom gap'**
  String get customGap;

  /// No description provided for @gapDefault.
  ///
  /// In en, this message translates to:
  /// **'Gap: {gap} (default)'**
  String gapDefault(String gap);

  /// No description provided for @gapCustom.
  ///
  /// In en, this message translates to:
  /// **'Gap: {gap} (custom)'**
  String gapCustom(String gap);

  /// No description provided for @resetGap.
  ///
  /// In en, this message translates to:
  /// **'Back to the default gap'**
  String get resetGap;

  /// No description provided for @joinBoat.
  ///
  /// In en, this message translates to:
  /// **'Same boat with…'**
  String get joinBoat;

  /// No description provided for @splitBoat.
  ///
  /// In en, this message translates to:
  /// **'Split the boat'**
  String get splitBoat;

  /// No description provided for @noStarters.
  ///
  /// In en, this message translates to:
  /// **'No athletes to time'**
  String get noStarters;

  /// No description provided for @noStartersHint.
  ///
  /// In en, this message translates to:
  /// **'Pick them in the session details.'**
  String get noStartersHint;

  /// No description provided for @startsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in'**
  String get startsIn;

  /// No description provided for @didNotStart.
  ///
  /// In en, this message translates to:
  /// **'Did not start'**
  String get didNotStart;

  /// No description provided for @didNotFinish.
  ///
  /// In en, this message translates to:
  /// **'Did not finish'**
  String get didNotFinish;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @restartTrial.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get restartTrial;

  /// No description provided for @restartTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the time trial over?'**
  String get restartTrialTitle;

  /// No description provided for @restartTrialMessage.
  ///
  /// In en, this message translates to:
  /// **'The times so far are lost.'**
  String get restartTrialMessage;

  /// No description provided for @leaveTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the running time trial?'**
  String get leaveTrialTitle;

  /// No description provided for @leaveTrialMessage.
  ///
  /// In en, this message translates to:
  /// **'The clock keeps going, you can come back to it.'**
  String get leaveTrialMessage;

  /// No description provided for @exitTrialMessage.
  ///
  /// In en, this message translates to:
  /// **'The time trial is still running. If you continue later, the clock keeps going meanwhile. If you finish, those who have not arrived get no time.'**
  String get exitTrialMessage;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @noTime.
  ///
  /// In en, this message translates to:
  /// **'No time'**
  String get noTime;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @restBetweenRounds.
  ///
  /// In en, this message translates to:
  /// **'Rest between rounds'**
  String get restBetweenRounds;

  /// No description provided for @indeterminate.
  ///
  /// In en, this message translates to:
  /// **'Until you move on'**
  String get indeterminate;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds'**
  String get rounds;

  /// No description provided for @tooLongTitle.
  ///
  /// In en, this message translates to:
  /// **'The workout is too long'**
  String get tooLongTitle;

  /// No description provided for @tooLongMessage.
  ///
  /// In en, this message translates to:
  /// **'With all the repeats it has {count} steps, at most {max} are allowed.'**
  String tooLongMessage(int count, int max);

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'10 seconds less'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'10 seconds more'**
  String get increase;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @exitWorkout.
  ///
  /// In en, this message translates to:
  /// **'Exit workout'**
  String get exitWorkout;

  /// No description provided for @exitWorkoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get exitWorkoutMessage;

  /// No description provided for @workoutParts.
  ///
  /// In en, this message translates to:
  /// **'Workout parts'**
  String get workoutParts;

  /// No description provided for @previousRound.
  ///
  /// In en, this message translates to:
  /// **'Previous round'**
  String get previousRound;

  /// No description provided for @nextRound.
  ///
  /// In en, this message translates to:
  /// **'Next round'**
  String get nextRound;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get team;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @noSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get noSessions;

  /// No description provided for @noSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Start or schedule one from a plan.'**
  String get noSessionsHint;

  /// No description provided for @noSessionsHintAthlete.
  ///
  /// In en, this message translates to:
  /// **'The sessions you take part in show up here.'**
  String get noSessionsHintAthlete;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get running;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get past;

  /// No description provided for @continueWorkout.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueWorkout;

  /// No description provided for @athleteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 athlete} other{{count} athletes}}'**
  String athleteCount(int count);

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan'**
  String get choosePlan;

  /// No description provided for @noPlans.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get noPlans;

  /// No description provided for @noPlansHint.
  ///
  /// In en, this message translates to:
  /// **'A plan can be started or scheduled any number of times.'**
  String get noPlansHint;

  /// No description provided for @newPlan.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get newPlan;

  /// No description provided for @editPlan.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get editPlan;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copyOf.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyOf(String name);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deletePlan.
  ///
  /// In en, this message translates to:
  /// **'Delete the plan?'**
  String get deletePlan;

  /// No description provided for @deletePlanMessage.
  ///
  /// In en, this message translates to:
  /// **'The sessions made from it stay.'**
  String get deletePlanMessage;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No times yet'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'After the time trials you can follow your progress here.'**
  String get noResultsHint;

  /// No description provided for @bestTime.
  ///
  /// In en, this message translates to:
  /// **'Best time'**
  String get bestTime;

  /// No description provided for @withoutDistance.
  ///
  /// In en, this message translates to:
  /// **'No distance'**
  String get withoutDistance;

  /// No description provided for @ownResults.
  ///
  /// In en, this message translates to:
  /// **'My results'**
  String get ownResults;

  /// No description provided for @workout.
  ///
  /// In en, this message translates to:
  /// **'The workout'**
  String get workout;

  /// No description provided for @distances.
  ///
  /// In en, this message translates to:
  /// **'Distances'**
  String get distances;

  /// No description provided for @noDistances.
  ///
  /// In en, this message translates to:
  /// **'No distances yet'**
  String get noDistances;

  /// No description provided for @newDistance.
  ///
  /// In en, this message translates to:
  /// **'New distance'**
  String get newDistance;

  /// No description provided for @editDistance.
  ///
  /// In en, this message translates to:
  /// **'Edit distance'**
  String get editDistance;

  /// No description provided for @distanceDescription.
  ///
  /// In en, this message translates to:
  /// **'Description, such as the route and the turns'**
  String get distanceDescription;

  /// No description provided for @length.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get length;

  /// No description provided for @athletes.
  ///
  /// In en, this message translates to:
  /// **'Athletes'**
  String get athletes;

  /// No description provided for @noAthletes.
  ///
  /// In en, this message translates to:
  /// **'No athletes yet'**
  String get noAthletes;

  /// No description provided for @newAthlete.
  ///
  /// In en, this message translates to:
  /// **'New athlete'**
  String get newAthlete;

  /// No description provided for @coaches.
  ///
  /// In en, this message translates to:
  /// **'Coaches'**
  String get coaches;

  /// No description provided for @noCoaches.
  ///
  /// In en, this message translates to:
  /// **'No coaches yet'**
  String get noCoaches;

  /// No description provided for @newCoach.
  ///
  /// In en, this message translates to:
  /// **'New coach'**
  String get newCoach;

  /// No description provided for @addOnTeamPage.
  ///
  /// In en, this message translates to:
  /// **'You can add them on the Team page.'**
  String get addOnTeamPage;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard the changes?'**
  String get discardChanges;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @sessionDetails.
  ///
  /// In en, this message translates to:
  /// **'Session details'**
  String get sessionDetails;

  /// No description provided for @plannedAt.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get plannedAt;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @noteHelper.
  ///
  /// In en, this message translates to:
  /// **'The athletes taking part can see it too.'**
  String get noteHelper;

  /// No description provided for @deleteSession.
  ///
  /// In en, this message translates to:
  /// **'Delete the session?'**
  String get deleteSession;

  /// No description provided for @deleteSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'Its note, weather and times are lost too.'**
  String get deleteSessionMessage;

  /// No description provided for @finishWorkout.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishWorkout;

  /// No description provided for @continueLater.
  ///
  /// In en, this message translates to:
  /// **'Continue later'**
  String get continueLater;

  /// No description provided for @exitSessionMessage.
  ///
  /// In en, this message translates to:
  /// **'If you continue later, the session stays among those in progress.'**
  String get exitSessionMessage;

  /// No description provided for @weather.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @weatherCondition.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get weatherCondition;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @windDirection.
  ///
  /// In en, this message translates to:
  /// **'Wind from'**
  String get windDirection;

  /// No description provided for @sunny.
  ///
  /// In en, this message translates to:
  /// **'Sunny'**
  String get sunny;

  /// No description provided for @partlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get partlyCloudy;

  /// No description provided for @cloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get cloudy;

  /// No description provided for @fog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get fog;

  /// No description provided for @rain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rain;

  /// No description provided for @storm.
  ///
  /// In en, this message translates to:
  /// **'Storm'**
  String get storm;

  /// No description provided for @snow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get snow;

  /// No description provided for @north.
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get north;

  /// No description provided for @northEast.
  ///
  /// In en, this message translates to:
  /// **'North-east'**
  String get northEast;

  /// No description provided for @east.
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get east;

  /// No description provided for @southEast.
  ///
  /// In en, this message translates to:
  /// **'South-east'**
  String get southEast;

  /// No description provided for @south.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get south;

  /// No description provided for @southWest.
  ///
  /// In en, this message translates to:
  /// **'South-west'**
  String get southWest;

  /// No description provided for @west.
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get west;

  /// No description provided for @northWest.
  ///
  /// In en, this message translates to:
  /// **'North-west'**
  String get northWest;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @data.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get data;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Save to a file'**
  String get export;

  /// No description provided for @exportHint.
  ///
  /// In en, this message translates to:
  /// **'Everything on this device, in one JSON file.'**
  String get exportHint;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'The file is saved.'**
  String get exported;

  /// No description provided for @teamServer.
  ///
  /// In en, this message translates to:
  /// **'Team server'**
  String get teamServer;

  /// No description provided for @joinTeam.
  ///
  /// In en, this message translates to:
  /// **'Join a team'**
  String get joinTeam;

  /// No description provided for @joinTeamHint.
  ///
  /// In en, this message translates to:
  /// **'The coaches plan together, the athletes see their sessions and results.'**
  String get joinTeamHint;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @scanInvite.
  ///
  /// In en, this message translates to:
  /// **'Scan an invite'**
  String get scanInvite;

  /// No description provided for @noCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera cannot be used'**
  String get noCamera;

  /// No description provided for @noCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Allow it in the settings of the phone, or type in the address and the code.'**
  String get noCameraHint;

  /// No description provided for @serverAddress.
  ///
  /// In en, this message translates to:
  /// **'Address of the server'**
  String get serverAddress;

  /// No description provided for @serverAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not an address.'**
  String get serverAddressInvalid;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I have an account'**
  String get haveAccount;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get haveCode;

  /// No description provided for @inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCode;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @chooseUsername.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get chooseUsername;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @choosePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get choosePassword;

  /// No description provided for @passwordHelper.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get passwordHelper;

  /// No description provided for @forgottenPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgotten password? A coach can give you a new invite code.'**
  String get forgottenPassword;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @logInAgain.
  ///
  /// In en, this message translates to:
  /// **'Log in again'**
  String get logInAgain;

  /// No description provided for @uploadDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload what you have so far?'**
  String get uploadDataTitle;

  /// No description provided for @uploadDataMessage.
  ///
  /// In en, this message translates to:
  /// **'There are people, plans or sessions on this device. They can become part of the team, or stay apart: then you find them here again once you log out.'**
  String get uploadDataMessage;

  /// No description provided for @dataKeptApartTitle.
  ///
  /// In en, this message translates to:
  /// **'What you have so far stays apart'**
  String get dataKeptApartTitle;

  /// No description provided for @dataKeptApartMessage.
  ///
  /// In en, this message translates to:
  /// **'As an athlete you can only read the data of the team. What was on this device does not go to the team, and you find it here again once you log out.'**
  String get dataKeptApartMessage;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get gotIt;

  /// No description provided for @keepApart.
  ///
  /// In en, this message translates to:
  /// **'Keep apart'**
  String get keepApart;

  /// No description provided for @upload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get upload;

  /// No description provided for @synced.
  ///
  /// In en, this message translates to:
  /// **'In sync'**
  String get synced;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @changesWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 change to upload} other{{count} changes to upload}}'**
  String changesWaiting(int count);

  /// No description provided for @updateServer.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateServer;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts and devices'**
  String get accounts;

  /// No description provided for @coach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coach;

  /// No description provided for @athlete.
  ///
  /// In en, this message translates to:
  /// **'Athlete'**
  String get athlete;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @lastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used: {date}'**
  String lastUsed(String date);

  /// No description provided for @signOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOutDevice;

  /// No description provided for @signOutDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out this device?'**
  String get signOutDeviceTitle;

  /// No description provided for @signOutDeviceMessage.
  ///
  /// In en, this message translates to:
  /// **'It has to log in again to sync. What it has not uploaded yet stays on it.'**
  String get signOutDeviceMessage;

  /// No description provided for @removeAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove account'**
  String get removeAccount;

  /// No description provided for @removeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the account of {name}?'**
  String removeAccountTitle(String name);

  /// No description provided for @removeAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'They cannot log in any more. Their results stay, and you can invite them again.'**
  String get removeAccountMessage;

  /// No description provided for @openInvites.
  ///
  /// In en, this message translates to:
  /// **'Open invites'**
  String get openInvites;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite to the app'**
  String get invite;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite for {name}'**
  String inviteTitle(String name);

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Scan it in the app under Settings, or send the link. It can be used once, and also resets a forgotten password.'**
  String get inviteMessage;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}'**
  String validUntil(String date);

  /// No description provided for @copyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get copyInvite;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of the team?'**
  String get logOutTitle;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'The data of the team is removed from this device, but stays on the server.'**
  String get logOutMessage;

  /// No description provided for @logOutPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 change is not uploaded yet, and will be lost.} other{{count} changes are not uploaded yet, and will be lost.}}'**
  String logOutPending(int count);

  /// No description provided for @errorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached.'**
  String get errorUnreachable;

  /// No description provided for @errorNotAServer.
  ///
  /// In en, this message translates to:
  /// **'There is no EvoStream server at this address.'**
  String get errorNotAServer;

  /// No description provided for @errorAppTooOld.
  ///
  /// In en, this message translates to:
  /// **'The server needs a different version of the app.'**
  String get errorAppTooOld;

  /// No description provided for @errorNoAuthorization.
  ///
  /// In en, this message translates to:
  /// **'The web server drops the header needed to log in. See the description of the server.'**
  String get errorNoAuthorization;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'You have to log in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorMigrationNeeded.
  ///
  /// In en, this message translates to:
  /// **'The server was updated. Its database has to be updated too.'**
  String get errorMigrationNeeded;

  /// No description provided for @errorRejected.
  ///
  /// In en, this message translates to:
  /// **'The server did not take some of the changes. They stay on this device.'**
  String get errorRejected;

  /// No description provided for @errorHttpsRequired.
  ///
  /// In en, this message translates to:
  /// **'The server can only be used over HTTPS.'**
  String get errorHttpsRequired;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get errorWrongCredentials;

  /// No description provided for @errorWrongCode.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong, used or expired.'**
  String get errorWrongCode;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'This username is taken.'**
  String get errorUsernameTaken;

  /// No description provided for @errorInvalidUsername.
  ///
  /// In en, this message translates to:
  /// **'The username has to be 3 to 50 characters: letters, digits, and . _ - @.'**
  String get errorInvalidUsername;

  /// No description provided for @errorInvalidPassword.
  ///
  /// In en, this message translates to:
  /// **'The password has to be at least 8 characters, and not too long.'**
  String get errorInvalidPassword;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in 15 minutes.'**
  String get errorTooManyAttempts;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server.'**
  String get errorServer;

  /// No description provided for @errorOtherPerson.
  ///
  /// In en, this message translates to:
  /// **'This is the account of someone else. Log out first to change accounts.'**
  String get errorOtherPerson;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hu':
      return AppLocalizationsHu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
