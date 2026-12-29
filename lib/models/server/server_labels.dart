import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/sync_service.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

extension ServerLabels on AppLocalizations {
  /// What to tell the user about a failed request.
  String serverError(Object? error) {
    return switch (error is ServerException ? error.code : error) {
      ServerException.unreachable => errorUnreachable,
      ServerException.notAServer || 'not_installed' => errorNotAServer,
      ServerException.appTooOld => errorAppTooOld,
      ServerException.noAuthorization => errorNoAuthorization,
      ServerException.unauthorized => errorUnauthorized,
      ServerException.migrationNeeded => errorMigrationNeeded,
      SyncService.rejected => errorRejected,
      'https_required' => errorHttpsRequired,
      'wrong_credentials' => errorWrongCredentials,
      'wrong_code' => errorWrongCode,
      'username_taken' => errorUsernameTaken,
      'invalid_username' => errorInvalidUsername,
      'invalid_password' => errorInvalidPassword,
      'too_many_attempts' => errorTooManyAttempts,
      _ => errorServer,
    };
  }
}

/// For an [AsyncView] that loads from the server.
Widget buildServerError(
  BuildContext context,
  Object error,
  VoidCallback retry,
) {
  return ErrorState(
    title: AppLocalizations.of(context).serverError(error),
    onRetry: retry,
  );
}

/// How the sync stands, for the user.
({IconData icon, String label, bool isError}) syncStatus(
  AppLocalizations l10n,
  SyncService sync,
) {
  final pending = sync.pending;
  final waiting = pending == 0 ? null : l10n.changesWaiting(pending);
  if (sync.isRunning) {
    return (icon: Icons.sync, label: l10n.syncing, isError: false);
  }
  if (!sync.isOnline || sync.error == ServerException.unreachable) {
    return (
      icon: Icons.cloud_off,
      label: [l10n.offline, ?waiting].join(' · '),
      isError: false,
    );
  }
  if (sync.error case final error?) {
    return (
      icon: Icons.sync_problem,
      label: l10n.serverError(error),
      isError: true,
    );
  }
  if (waiting != null) {
    return (icon: Icons.cloud_upload, label: waiting, isError: false);
  }
  return (icon: Icons.cloud_done, label: l10n.synced, isError: false);
}
