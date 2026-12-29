import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/sync_service.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/server/accounts_screen.dart';
import 'package:evostream/models/server/join_screen.dart';
import 'package:evostream/models/server/server_labels.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final now = clock.now();
    final records = await context.data.store.exportAll();
    final json = const JsonEncoder.withIndent(' ').convert({
      'app': 'evostream',
      'exportedAt': now.millisecondsSinceEpoch,
      'records': [for (final record in records) record.toJson()],
    });
    final file = await FilePicker.saveFile(
      fileName: 'evostream-${now.toIso8601String().substring(0, 10)}.json',
      bytes: utf8.encode(json),
      mimeType: 'application/json',
    );
    if (file != null && context.mounted) {
      Toast(message: l10n.exported, status: .success).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sync = context.data.sync;
    return AppPage.fixed(
      title: l10n.settings,
      body: ListView(
        children: [
          CollapsibleSection(
            title: l10n.teamServer,
            child: sync == null ? const _NoServer() : _Server(sync),
          ),
          CollapsibleSection(
            title: l10n.data,
            child: Tile(
              title: l10n.export,
              subtitle: l10n.exportHint,
              maxSubtitleLines: 3,
              icon: Icons.save_alt,
              onTap: () => _export(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoServer extends StatelessWidget {
  const _NoServer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Tile(
      title: l10n.joinTeam,
      subtitle: l10n.joinTeamHint,
      maxSubtitleLines: 3,
      icon: Icons.cloud,
      onTap: () => openJoinScreen(context),
    );
  }
}

class _Server extends StatelessWidget {
  const _Server(this.sync);

  final SyncService sync;

  Future<void> _migrate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      await sync.client.post('migrate');
      await sync.sync();
    } on ServerException catch (e) {
      if (!context.mounted) return;
      Toast(message: l10n.serverError(e), status: .error).show(context);
    }
  }

  Future<void> _disconnect(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final host = context.dataHost;
    final sure = await DialogBuilder(
      title: l10n.logOutTitle,
      message: [
        if (sync.pending > 0) l10n.logOutPending(sync.pending),
        l10n.logOutMessage,
      ].join('\n\n'),
      tone: context.tokens.colors.error,
    ).confirm(context, confirmLabel: l10n.logOut);
    if (sure) await host.disconnect();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.tokens.colors;
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final (:icon, :label, :isError) = syncStatus(l10n, sync);
        return Column(
          children: [
            Tile(
              title: sync.user.name,
              subtitle: '${sync.client.server}',
              leading: Avatar(name: sync.user.name),
            ),
            Tile(
              title: label,
              maxTitleLines: 4,
              icon: icon,
              iconColor: isError ? colors.error.content : null,
              trailing: switch (sync.error) {
                ServerException.unauthorized => Button.tonal(
                  size: .sm,
                  label: l10n.logIn,
                  onPressed: () => openJoinScreen(context, again: true),
                ),
                ServerException.migrationNeeded when sync.user.isCoach =>
                  Button.tonal(
                    size: .sm,
                    label: l10n.updateServer,
                    selfLoading: true,
                    onPressed: () => _migrate(context),
                  ),
                _ => Button.icon(
                  icon: Icons.refresh,
                  tooltip: l10n.syncNow,
                  loading: sync.isRunning,
                  onPressed: sync.sync,
                ),
              },
            ),
            Tile(
              title: l10n.accounts,
              icon: Icons.devices,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const AccountsScreen(),
                ),
              ),
            ),
            Tile(
              title: l10n.logOut,
              icon: Icons.logout,
              onTap: () => _disconnect(context),
            ),
          ],
        );
      },
    );
  }
}
