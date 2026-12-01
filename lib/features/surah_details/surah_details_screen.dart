import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Phase 2 placeholder: shows only the route argument. No religious content.
class SurahDetailsScreen extends StatelessWidget {
  const SurahDetailsScreen({super.key, required this.args});

  final SurahRouteArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(title: l10n.surahDetailsTitle(args.number));
  }
}
