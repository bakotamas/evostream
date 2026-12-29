import 'package:evostream/data/data_host.dart';
import 'package:evostream/data/database.dart';
import 'package:evostream/data/person_repository.dart';
import 'package:evostream/data/session_repository.dart';
import 'package:evostream/data/sync/sync_service.dart';
import 'package:evostream/data/sync/sync_store.dart';
import 'package:evostream/data/trial_distance_repository.dart';
import 'package:evostream/data/trial_repository.dart';
import 'package:evostream/data/workout_repository.dart';
import 'package:flutter/widgets.dart';

/// Everything the app stores, a repository for each kind.
class AppData {
  AppData(AppDatabase db, {this.sync})
    : store = SyncStore(db),
      athletes = PersonRepository(db, db.athletes),
      coaches = PersonRepository(db, db.coaches),
      distances = TrialDistanceRepository(db),
      workouts = WorkoutRepository(db),
      sessions = SessionRepository(db),
      trials = TrialRepository(db);

  final PersonRepository athletes;
  final PersonRepository coaches;
  final TrialDistanceRepository distances;
  final WorkoutRepository workouts;
  final SessionRepository sessions;
  final TrialRepository trials;

  final SyncStore store;

  /// Null without a team server.
  final SyncService? sync;

  /// Whether the user may change the data. An athlete of a team only reads
  /// it, the server takes nothing from them.
  bool get isCoach => sync?.user.isCoach ?? true;
}

/// Gives the app its [data]. Goes above the navigator, so that every page
/// reaches it.
class AppDataScope extends InheritedWidget {
  const AppDataScope({
    required this.data,
    required super.child,
    this.host,
    super.key,
  });

  final AppData data;

  /// Where the data comes from. Null in tests that do not change that.
  final DataHost? host;

  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}

extension AppDataContext on BuildContext {
  /// The data of the app, without rebuilding when it is replaced, so that
  /// callbacks can use it too.
  AppData get data => getInheritedWidgetOfExactType<AppDataScope>()!.data;

  DataHost get dataHost => getInheritedWidgetOfExactType<AppDataScope>()!.host!;
}
