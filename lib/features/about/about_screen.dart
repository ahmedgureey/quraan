import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/section_header.dart';

/// Sections Settings can deep-link to.
enum AboutSection { sources, privacy }

/// Purpose, structure, methodology, verification policy, privacy, disclaimer
/// and version (SCREEN_FLOW.md §2.7). States honestly that no religious
/// content has been reviewed yet.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key, this.initialSection});

  final AboutSection? initialSection;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final _sectionKeys = {for (final s in AboutSection.values) s: GlobalKey()};

  @override
  void initState() {
    super.initState();
    final target = widget.initialSection;
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _sectionKeys[target]!.currentContext;
        if (context != null) {
          unawaited(
            Scrollable.ensureVisible(
              context,
              duration: const Duration(milliseconds: 250),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.typography;
    final sources = [
      l10n.sourceSaadi,
      l10n.sourceIbnKathir,
      l10n.sourceMuyassar,
      l10n.sourceMukhtasar,
    ];

    return Scaffold(
      appBar: AppTopBar(title: l10n.aboutTitle),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.xxl,
          ),
          child: ReadableWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: BrandMark(size: 88)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.appTitle,
                  style: type.pageTitle,
                  textAlign: TextAlign.center,
                ),
                Text(
                  '${l10n.settingsVersion} $kAppVersion ($kAppBuildNumber)',
                  style: type.supporting,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),

                _Block(
                  icon: AppIcons.info,
                  title: l10n.aboutPurposeTitle,
                  body: l10n.aboutPurposeBody,
                ),

                SectionHeader(
                  icon: AppIcons.surahList,
                  title: l10n.aboutSectionsTitle,
                ),
                AppCard(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Feature(
                        icon: AppIcons.overview,
                        title: l10n.sectionOverview,
                        body: l10n.aboutOverviewDesc,
                      ),
                      _Feature(
                        icon: AppIcons.commands,
                        title: l10n.sectionCommands,
                        body: l10n.aboutCommandsDesc,
                      ),
                      _Feature(
                        icon: AppIcons.prohibitions,
                        title: l10n.sectionProhibitions,
                        body: l10n.aboutProhibitionsDesc,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aboutKindsBody, style: type.body),
                const _Gap(),

                KeyedSubtree(
                  key: _sectionKeys[AboutSection.sources],
                  child: _Block(
                    icon: AppIcons.references,
                    title: l10n.aboutMethodTitle,
                    body: l10n.aboutMethodBody,
                    extra: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final source in sources)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: AppSpacing.xs,
                              start: AppSpacing.xs,
                            ),
                            child: Text('•  $source', style: type.body),
                          ),
                      ],
                    ),
                  ),
                ),

                _Block(
                  icon: AppIcons.verification,
                  title: l10n.aboutVerificationTitle,
                  body: l10n.aboutVerificationBody,
                ),

                KeyedSubtree(
                  key: _sectionKeys[AboutSection.privacy],
                  child: _Block(
                    icon: AppIcons.offline,
                    title: l10n.aboutOfflineTitle,
                    body: l10n.aboutOfflineBody,
                  ),
                ),

                SectionHeader(
                  icon: AppIcons.warning,
                  title: l10n.aboutDisclaimerTitle,
                ),
                ContentNotice(message: l10n.aboutDisclaimerBody),
                const _Gap(),

                AppSecondaryButton(
                  icon: AppIcons.licenses,
                  label: l10n.aboutLicenses,
                  expand: true,
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: l10n.appTitle,
                    applicationVersion: '$kAppVersion ($kAppBuildNumber)',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({
    required this.icon,
    required this.title,
    required this.body,
    this.extra,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(icon: icon, title: title),
      Text(body, style: context.typography.body),
      ?extra,
      const _Gap(),
    ],
  );
}

/// Icon + title + description row (no card).
class _Feature extends StatelessWidget {
  const _Feature({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final type = context.typography;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconTile(icon),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: type.surahName),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(body, style: type.supporting),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => const SizedBox(height: AppSpacing.xl);
}
