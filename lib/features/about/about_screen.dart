import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/widgets/placeholder_scaffold.dart';

/// Phase 2 placeholder. Shows an offline asset-loading diagnostic.
/// Real About content (sources, review policy, versions) comes in Phase 4.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  Future<Map<String, Object?>>? _check;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _check ??= AppScope.of(context).assetLoader
        .loadObject(AssetPaths.setupCheck);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScaffold(
      title: l10n.aboutTitle,
      children: [
        FutureBuilder<Map<String, Object?>>(
          future: _check,
          builder: (context, snapshot) => switch (snapshot) {
            AsyncSnapshot(hasError: true) => Text(l10n.contentLoadError),
            AsyncSnapshot(hasData: true) => Text(l10n.assetCheckPassed),
            _ => Text(l10n.loading),
          },
        ),
      ],
    );
  }
}
