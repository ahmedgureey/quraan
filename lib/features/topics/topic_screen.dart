import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../app/content_error_message.dart';
import '../../app/routes.dart';
import '../../core/constants/app_language.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/content_notice.dart';
import '../../core/widgets/readable_width.dart';
import '../../core/widgets/reference_label.dart';
import '../../core/widgets/state_views.dart';
import '../../data/content_exception.dart';
import '../../data/models/surah_summary.dart';
import '../../data/repositories/surah_repository.dart';
import '../surah_list/surah_formatting.dart';

typedef _TopicPage = ({
  String title,
  List<TeachingDocument> teachings,
  Map<int, SurahSummary> surahs,
  bool incomplete,
});

/// The teachings of one topic from all Surahs, in Surah order (SCREEN_FLOW.md
/// §2.10). A tap opens the teaching in its Surah, with its explanation and
/// sources.
class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  Future<_TopicPage>? _page;
  AppLanguage? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppLocales.of(context);
    if (_language == language) return;
    _language = language;
    _page = _load(AppScope.of(context).surahRepository, language);
  }

  Future<_TopicPage> _load(
    SurahRepository repository,
    AppLanguage language,
  ) async {
    final topic = (await repository.topics(language))
        .where((t) => t.id == widget.topicId)
        .firstOrNull;
    if (topic == null) {
      throw ContentNotFoundException('no topic ${widget.topicId}');
    }
    final index = await repository.teachingSearchIndex(language);
    return (
      title: topic.name.of(language)!,
      teachings: index.teachings(topic.teachings.toSet()),
      surahs: {for (final s in await repository.listSurahs()) s.number: s},
      incomplete: topic.teachings.any(
        (id) => index.unreadable.contains(int.parse(id.substring(0, 3))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<_TopicPage>(
      future: _page,
      builder: (context, snapshot) {
        final page = snapshot.data;
        return Scaffold(
          appBar: AppTopBar(title: page?.title ?? l10n.topicsHeading),
          body: SafeArea(
            child: snapshot.hasError
                ? ErrorView(
                    message: contentErrorMessage(l10n, snapshot.error!),
                    onRetry: () => setState(() {
                      _language = null;
                      didChangeDependencies();
                    }),
                  )
                : page == null
                ? const LoadingView()
                : _list(context, page),
          ),
        );
      },
    );
  }

  Widget _list(BuildContext context, _TopicPage page) {
    final l10n = AppLocalizations.of(context);
    if (page.teachings.isEmpty && !page.incomplete) {
      return EmptyView(message: l10n.translationUnavailable);
    }
    final notice = page.incomplete ? 1 : 0;
    return ListView.builder(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xl,
      ),
      itemCount: page.teachings.length + notice,
      itemBuilder: (context, i) => ReadableWidth(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xs),
          child: i < notice
              ? ContentNotice(message: l10n.surahIncomplete)
              : _row(context, page, page.teachings[i - notice]),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, _TopicPage page, TeachingDocument doc) {
    final l10n = AppLocalizations.of(context);
    final surah = page.surahs[doc.surahNumber];
    return AppCard(
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            key: ValueKey('topic-teaching-${doc.itemId}'),
            onTap: () =>
                openSurah(context, doc.surahNumber, focusItemId: doc.itemId),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xxs,
                      children: [
                        Text(
                          doc.title ?? doc.text,
                          style: context.typography.rowTitle,
                        ),
                        Text(
                          [
                            if (surah != null)
                              numberedSurahName(surah, AppLocales.of(context)),
                            for (final v in doc.verses) v.label(l10n),
                          ].join(' · '),
                          style: context.typography.supporting,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    AppIcons.chevron,
                    size: AppIconSize.md,
                    color: context.colors.icon,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
