import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/server/join_screen.dart';
import 'package:evostream/models/server/server_labels.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

/// Shows how the sync stands, and syncs when it is tapped. Nothing without a
/// team server.
class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.data.sync;
    if (sync == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.tokens.colors;

    Future<void> syncNow() async {
      if (sync.error == ServerException.unauthorized) {
        openJoinScreen(context, again: true);
        return;
      }
      await sync.sync();
      if (!context.mounted) return;
      final status = syncStatus(l10n, sync);
      Toast(
        message: status.label,
        status: status.isError ? .error : .neutral,
      ).show(context);
    }

    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final (:icon, :label, :isError) = syncStatus(l10n, sync);
        final tone = isError ? colors.error : colors.neutral;
        if (sync.pending > 0 && !sync.isRunning) {
          return Semantics(
            label: label,
            child: Button(
              type: .flat,
              tone: tone,
              icon: icon,
              label: '${sync.pending}',
              onPressed: syncNow,
            ),
          );
        }
        return Button.icon(
          icon: icon,
          tone: tone,
          tooltip: label,
          onPressed: syncNow,
        );
      },
    );
  }
}
