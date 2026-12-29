import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/person/person.dart';
import 'package:evostream/models/server/server_labels.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// Shows a new invite for [person], to scan or to send.
Future<void> showInvite(
  BuildContext context,
  Person person, {
  required bool isCoach,
}) {
  final l10n = AppLocalizations.of(context);
  final data = context.data;
  final sync = data.sync!;

  Future<({String code, DateTime expiresAt})> create() async {
    // The server has to know the person first.
    await sync.sync();
    if (sync.error case final error?) throw ServerException(error);
    final invite = await sync.client.post('invites', {
      'role': isCoach ? 'coach' : 'athlete',
      'profileId': await data.store.uuidOfPerson(person.id, isCoach: isCoach),
    });
    return (
      code: invite['code'] as String,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        invite['expiresAt'] as int,
      ),
    );
  }

  return DialogBuilder(
    title: l10n.inviteTitle(person.name),
    message: l10n.inviteMessage,
    child: AsyncView(
      load: create,
      errorBuilder: buildServerError,
      builder: (context, invite) {
        final typography = context.tokens.typography;
        final link = '${inviteLink(sync.client.server, invite.code)}';
        return Column(
          mainAxisSize: .min,
          spacing: 8,
          children: [
            QrImageView(
              data: link,
              size: 220,
              // Has to be dark on light, in the dark theme too.
              backgroundColor: Colors.white,
            ),
            SelectableText(invite.code, style: typography.titleLg),
            Text(l10n.validUntil(invite.expiresAt.formatDateTime(context))),
            CopyButton(text: link, tooltip: l10n.copyInvite),
          ],
        );
      },
    ),
  ).alert(context, okLabel: l10n.done);
}
