import 'package:flutter/material.dart';

import '../localization/generated/app_localizations.dart';

/// Temporary scaffold for Phase 2 screens. Clearly labelled as a placeholder.
/// Replaced by the real screens in Phase 4.
class PlaceholderScaffold extends StatelessWidget {
  const PlaceholderScaffold({
    super.key,
    required this.title,
    this.actions = const [],
    this.children = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsetsDirectional.all(12),
                child: Text(l10n.placeholderNotice),
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
