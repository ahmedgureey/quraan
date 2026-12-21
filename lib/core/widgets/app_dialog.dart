import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';

/// Confirmation dialog with localized Cancel / Confirm. Returns `true` only
/// when the user confirms. Use for irreversible actions (e.g. reset settings).
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      // scrollable: title, message and buttons scroll together, so the
      // dialog fits a landscape phone at 2x text (it overflowed before).
      return AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelAction),
          ),
          TextButton(
            style: destructive
                ? TextButton.styleFrom(foregroundColor: scheme.error)
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel ?? l10n.confirmAction),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
