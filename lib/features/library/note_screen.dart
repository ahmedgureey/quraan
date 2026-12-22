import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_locales.dart';
import '../../core/localization/generated/app_localizations.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/text_direction.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/readable_width.dart';
import '../../data/models/surah_summary.dart';
import '../surah_list/surah_formatting.dart';
import 'user_data_messages.dart';

/// Writes, edits and deletes the reader's note about one Surah. Plain text
/// in any language; the text direction follows what is written.
class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key, required this.number});

  final int number;

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  TextEditingController? _text;
  Future<List<SurahSummary>>? _surahs;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = AppScope.of(context);
    _surahs ??= scope.surahRepository.listSurahs();
    _text ??= TextEditingController(text: scope.userData.note(widget.number));
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  String get _stored => AppScope.of(context).userData.note(widget.number) ?? '';

  bool get _changed => _text!.text.trim() != _stored.trim();

  Future<void> _store(String text, String message) async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await AppScope.of(context).userData
        .setNote(widget.number, text);
    if (!mounted) return;
    setState(() => _saving = false);
    final l10n = AppLocalizations.of(context);
    if (!saved) {
      // Stay here with the text, so nothing written is lost.
      showAppMessage(context, l10n.userDataSaveFailed);
      return;
    }
    showAppMessage(context, message);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteNote,
      message: l10n.deleteNoteMessage,
      confirmLabel: l10n.deleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _store('', l10n.noteDeleted);
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.discardNoteTitle,
      message: l10n.discardNoteMessage,
      confirmLabel: l10n.discardAction,
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLocales.of(context);
    final type = context.typography;
    return ListenableBuilder(
      listenable: _text!,
      builder: (context, _) => PopScope(
        canPop: !_changed,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_saving) unawaited(_leave());
        },
        child: Scaffold(
          appBar: AppTopBar(
            title: l10n.noteTitle,
            actions: [
              if (_stored.isNotEmpty)
                AppIconButton(
                  key: const ValueKey('note-delete'),
                  icon: AppIcons.delete,
                  tooltip: l10n.deleteNote,
                  onPressed: _saving ? null : _delete,
                ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.md,
              ),
              children: [
                ReadableWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FutureBuilder<List<SurahSummary>>(
                        future: _surahs,
                        builder: (context, snapshot) {
                          final surah = snapshot.data
                              ?.where((s) => s.number == widget.number)
                              .firstOrNull;
                          return Text(
                            surah == null
                                ? l10n.surahNumberLabel(widget.number)
                                : numberedSurahName(surah, language),
                            style: type.sectionHeading,
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        key: const ValueKey('note-field'),
                        controller: _text,
                        autofocus: _stored.isEmpty,
                        minLines: 5,
                        maxLines: null,
                        maxLength: kMaxNoteLength,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        style: type.body,
                        textDirection: directionOfText(
                          _text!.text,
                          Directionality.of(context),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.noteHint,
                          hintMaxLines: 3,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(l10n.noteStorageInfo, style: type.supporting),
                      const SizedBox(height: AppSpacing.lg),
                      AppPrimaryButton(
                        key: const ValueKey('note-save'),
                        label: l10n.saveAction,
                        expand: true,
                        // An empty text is not a note; deleting is its own,
                        // confirmed action.
                        onPressed:
                            _saving || !_changed || _text!.text.trim().isEmpty
                            ? null
                            : () => _store(_text!.text.trim(), l10n.noteSaved),
                      ),
                    ],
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
