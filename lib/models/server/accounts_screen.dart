import 'package:evostream/components/editable_list.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/data/sync/server_user.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/server/server_labels.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

typedef _Json = Map<String, dynamic>;

/// Who can use the team server, from which devices, and who is invited.
class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  int _reloads = 0;

  ServerClient get _client => context.data.sync!.client;

  Future<({List<_Json> accounts, List<(String, DateTime)> invites})>
  _load() async {
    final AppData(:store, :isCoach) = context.data;
    final client = _client;
    final devices = await client.get('devices');
    // Only a coach can invite.
    final invites = isCoach
        ? await client.get('invites')
        : const {'invites': <_Json>[]};
    return (
      accounts: (devices['accounts'] as List).cast<_Json>(),
      invites: [
        for (final invite in (invites['invites'] as List).cast<_Json>())
          (
            await store.nameOfPerson(
              invite['profileId'] as String,
              isCoach: invite['role'] == 'coach',
            ),
            DateTime.fromMillisecondsSinceEpoch(invite['expiresAt'] as int),
          ),
      ],
    );
  }

  /// Takes away the access that [what] tells, if the user is sure.
  Future<void> _revoke(
    _Json what, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    final client = _client;
    final sure = await DialogBuilder(
      title: title,
      message: message,
      tone: context.tokens.colors.error,
    ).confirm(context, confirmLabel: confirmLabel);
    if (!sure) return;
    try {
      await client.post('devices', what);
    } on ServerException catch (e) {
      if (mounted) {
        Toast(message: l10n.serverError(e), status: .error).show(context);
      }
    }
    if (mounted) setState(() => _reloads++);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppPage.fixed(
        title: l10n.accounts,
        body: SafeArea(
          top: false,
          child: AsyncView(
            load: _load,
            reloadKey: _reloads,
            errorBuilder: buildServerError,
            builder: (context, loaded) => ListView(
              children: [
                for (final account in loaded.accounts)
                  ..._buildAccount(account),
                if (loaded.invites.isNotEmpty)
                  CollapsibleSection(
                    title: l10n.openInvites,
                    child: Column(
                      children: [
                        for (final (name, expiresAt) in loaded.invites)
                          Tile(
                            title: name,
                            subtitle: l10n.validUntil(
                              expiresAt.formatDateTime(context),
                            ),
                            icon: Icons.mail,
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAccount(_Json account) {
    final l10n = AppLocalizations.of(context);
    final user = ServerUser.fromJson(account);
    return [
      Tile(
        title: user.name,
        subtitle: [
          user.username,
          if (user.isCoach) l10n.coach else l10n.athlete,
        ].join(' · '),
        leading: Avatar(name: user.name),
        trailing: user.id == context.data.sync!.user.id
            ? null
            : MoreButton(
                entries: [
                  .action(
                    title: l10n.removeAccount,
                    icon: Icons.person_remove,
                    onSelected: () => _revoke(
                      {'accountId': user.id},
                      title: l10n.removeAccountTitle(user.name),
                      message: l10n.removeAccountMessage,
                      confirmLabel: l10n.remove,
                    ),
                  ),
                ],
              ),
      ),
      for (final device in (account['devices'] as List).cast<_Json>())
        Padding(
          padding: const .only(left: 40),
          child: Tile(
            title: device['name'] as String,
            subtitle: device['current'] as bool
                ? l10n.thisDevice
                : l10n.lastUsed(
                    DateTime.fromMillisecondsSinceEpoch(
                      device['usedAt'] as int,
                    ).formatDateTime(context),
                  ),
            icon: Icons.smartphone,
            dense: true,
            trailing: device['current'] as bool
                ? null
                : Button.icon(
                    icon: Icons.logout,
                    tooltip: l10n.signOutDevice,
                    tone: context.tokens.colors.neutral,
                    onPressed: () => _revoke(
                      {'deviceId': device['id']},
                      title: l10n.signOutDeviceTitle,
                      message: l10n.signOutDeviceMessage,
                      confirmLabel: l10n.signOutDevice,
                    ),
                  ),
          ),
        ),
    ];
  }
}
