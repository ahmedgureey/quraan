import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Tags [child]'s text with its language for screen readers, so e.g.
/// "العربية" or an Arabic Surah name is spoken with an Arabic voice inside a
/// Somali or English interface (TalkBack/VoiceOver language switching).
class LocaleTagged extends StatelessWidget {
  const LocaleTagged({
    super.key,
    required this.text,
    required this.locale,
    required this.child,
  });

  /// The exact text [child] shows.
  final String text;
  final Locale locale;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    attributedLabel: AttributedString(
      text,
      attributes: [
        LocaleStringAttribute(
          range: TextRange(start: 0, end: text.length),
          locale: locale,
        ),
      ],
    ),
    child: ExcludeSemantics(child: child),
  );
}
