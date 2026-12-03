import 'package:flutter/foundation.dart';

const _letters = {
  'a': 0,
  'ay': 0,
  'b': 1,
  'be': 1,
  'bee': 1,
  'c': 2,
  'see': 2,
  'sea': 2,
  'd': 3,
  'dee': 3,
};
const _prefixes = {'option', 'answer', 'letter'};
const _articles = {'a', 'an', 'the'};
const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ç': 'c', //
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ì': 'i', 'í': 'i', 'î': 'i', //
  'ï': 'i', 'ñ': 'n', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y',
};
final _wordChar = RegExp(r'[a-z0-9]');

/// Index of the option the first deciding phrase in [heard] picks, or null.
int? matchSpokenOption(Iterable<String> heard, List<String> options) {
  final optionWords = [for (final o in options) _content(_words(o))];
  for (final phrase in heard) {
    final index = _matchPhrase(_words(phrase), optionWords);
    if (index != null) return index;
  }
  return null;
}

int? _matchPhrase(List<String> words, List<List<String>> options) {
  if (words.isEmpty) return null;
  final heard = _content(words);

  final exact = _where(options, (o) => listEquals(o, heard));
  if (exact.isNotEmpty) return exact.length == 1 ? exact.single : null;

  final rest = words.length == 2 && _prefixes.contains(words.first)
      ? words.sublist(1)
      : words;
  final letter = rest.length == 1 ? _letters[rest.single] : null;
  if (letter != null && letter < options.length) return letter;

  final named = _where(options, (o) => _containsRun(heard, o));
  final longest = [
    for (final i in named)
      if (!named.any(
        (j) =>
            options[j].length > options[i].length &&
            _containsRun(options[j], options[i]),
      ))
        i,
  ];
  if (longest.isNotEmpty) return longest.length == 1 ? longest.single : null;

  final partOf = _where(options, (o) => _containsRun(o, heard));
  return partOf.length == 1 ? partOf.single : null;
}

List<int> _where(
  List<List<String>> options,
  bool Function(List<String>) test,
) => [
  for (final (i, o) in options.indexed)
    if (o.isNotEmpty && test(o)) i,
];

/// Lowercase words with accents folded, apostrophes dropped and other
/// punctuation treated as spaces.
List<String> _words(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    if (char == "'" || char == '’') continue;
    final folded = _accents[char] ?? char;
    buffer.write(_wordChar.hasMatch(folded) ? folded : ' ');
  }
  return buffer.toString().split(' ').where((w) => w.isNotEmpty).toList();
}

/// [words] without articles, unless that leaves nothing.
List<String> _content(List<String> words) {
  final content = words.where((w) => !_articles.contains(w)).toList();
  return content.isEmpty ? words : content;
}

bool _containsRun(List<String> haystack, List<String> needle) {
  if (needle.isEmpty || needle.length > haystack.length) return false;
  for (var start = 0; start + needle.length <= haystack.length; start++) {
    if (listEquals(haystack.sublist(start, start + needle.length), needle)) {
      return true;
    }
  }
  return false;
}
