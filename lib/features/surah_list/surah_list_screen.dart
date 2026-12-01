import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Home screen. Phase 2 placeholder: verifies navigation only.
/// The real 114-Surah list is built in Phase 4 from Phase 3 data.
class SurahListScreen extends StatelessWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      title: l10n.surahListTitle,
      actions: [
        IconButton(
          tooltip: l10n.searchTitle,
          icon: const Icon(Icons.search),
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.search),
        ),
        IconButton(
          tooltip: l10n.settingsTitle,
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
        ),
      ],
      children: [
        OutlinedButton(
          key: const ValueKey('open-sample-surah'),
          onPressed: () => Navigator.of(context).pushNamed(
            AppRoutes.surah,
            arguments: const SurahRouteArgs(number: 1),
          ),
          child: Text(l10n.openSampleSurah),
        ),
      ],
    );
  }
}
