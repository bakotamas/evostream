import 'package:evostream/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:splice_ui/splice_ui.dart';

/// Asks before the page is left without saving its changes.
class DiscardGuard extends StatelessWidget {
  const DiscardGuard({
    required this.hasChanges,
    required this.child,
    super.key,
  });

  final bool hasChanges;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return UnsavedChangesScope(
      hasChanges: hasChanges,
      dialog: DialogBuilder(
        title: l10n.discardChanges,
        tone: context.tokens.colors.error,
      ),
      confirmLabel: l10n.discard,
      child: child,
    );
  }
}
