import 'package:flutter/material.dart';

import '../../core/localization/generated/app_localizations.dart';

/// Shows [message] at the bottom, replacing any older one. With [onUndo] it
/// also offers "Undo".
void showAppMessage(
  BuildContext context,
  String message, {
  VoidCallback? onUndo,
}) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        // With an action a snack bar would otherwise stay until dismissed.
        persist: false,
        action: onUndo == null
            ? null
            : SnackBarAction(label: l10n.undoAction, onPressed: onUndo),
      ),
    );
}

/// Tells the reader when [saved] turns out false.
Future<void> reportIfNotSaved(BuildContext context, Future<bool> saved) async {
  if (await saved || !context.mounted) return;
  showAppMessage(context, AppLocalizations.of(context).userDataSaveFailed);
}
