// DEVELOPMENT RESEARCH TOOL — not part of the app.
// Prints the commentary on selected verses from a downloaded Tafsir file
// (see fetch_tafsir.dart).
//
//   dart run tool/research/verses.dart <file> <maxChars> <S:A>...
//   dart run tool/research/verses.dart tool/research/cache/3_saadi.txt 600 3:102 3:103
import 'dart:io';

void main(List<String> args) {
  if (args.length < 3) {
    stderr.writeln('usage: verses.dart <file> <maxChars> <S:A>...');
    exitCode = 64;
    return;
  }
  final max = int.parse(args[1]);
  final blocks = <String, StringBuffer>{};
  StringBuffer? current;
  for (final line in File(args[0]).readAsLinesSync()) {
    if (line.startsWith('### ')) {
      current = blocks.putIfAbsent(line.substring(4).trim(), StringBuffer.new);
    } else {
      current?.writeln(line);
    }
  }
  for (final key in args.skip(2)) {
    final text = (blocks[key]?.toString() ?? '(missing)')
        .replaceAll('\n', ' ')
        .trim();
    stdout.writeln(
      '[$key] ${text.length > max ? '${text.substring(0, max)}…' : text}',
    );
  }
}
