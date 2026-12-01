import 'package:flutter/material.dart';

import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Phase 2 placeholder. Search is implemented in Phase 5.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      PlaceholderScaffold(title: AppLocalizations.of(context).searchTitle);
}
