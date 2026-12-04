import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/voice/spoken_option_matcher.dart';

void main() {
  const planets = ['Jupiter', 'Mercury', 'Saturn', 'Neptune'];

  int? match(String heard, [List<String> options = planets]) =>
      matchSpokenOption([heard], options);

  test('ignores case', () {
    expect(match('MERCURY'), 1);
    expect(match('Option B'), 1);
    expect(match('b'), 1);
  });

  test('accepts option, answer and letter prefixes', () {
    expect(match('option b'), 1);
    expect(match('answer c'), 2);
    expect(match('letter d'), 3);
    expect(match('option'), isNull);
  });

  test('accepts letter homophones only as the whole phrase', () {
    expect(match('bee'), 1);
    expect(match('see'), 2);
    expect(match('sea'), 2);
    expect(match('dee'), 3);
    expect(match('ay'), 0);
    expect(match('i see'), isNull);
  });

  test('refuses a letter beyond the options', () {
    expect(match('d', ['True', 'False']), isNull);
    expect(match('b', ['True', 'False']), 1);
  });

  test('matches whole words, not parts of words', () {
    expect(match('marsupial', ['Mars', 'Venus']), isNull);
    expect(match('maybe'), isNull);
  });

  test('finds the option inside a sentence', () {
    expect(match('I think it\'s Mercury'), 1);
    expect(match('Mercury.'), 1);
  });

  test('refuses a phrase naming two options', () {
    expect(match('Mercury or Jupiter'), isNull);
  });

  test('prefers the longer of two nested options, exact text first', () {
    const cities = ['York', 'New York'];
    expect(match('new york', cities), 1);
    expect(match('york', cities), 0);
    expect(match('I think new york', cities), 1);
  });

  test('matches part of an option only when one option has it', () {
    const states = ['New York', 'New Jersey'];
    expect(match('new', states), isNull);
    expect(match('jersey', states), 1);
    expect(match('roosevelt', ['Franklin D. Roosevelt', 'Truman']), 0);
  });

  test('ignores articles', () {
    const sky = ['The Sun', 'The Moon', 'Mars', 'Venus'];
    expect(match('moon', sky), 1);
    expect(match("it's the moon", sky), 1);
    expect(match('the', sky), isNull);
  });

  test('"a" alone picks option A', () {
    expect(match('a'), 0);
  });

  test('option text beats a letter homophone', () {
    expect(match('sea', ['Sea', 'Lake', 'River', 'Pond']), 0);
  });

  test('ignores accents and apostrophes', () {
    expect(match('pokemon', ['Pokémon', 'Zelda']), 0);
    expect(match('assassins creed', ['Halo', "Assassin's Creed"]), 1);
  });

  test('matches numeric answers as spoken digits only', () {
    const years = ['1987', '1989', '1991', '1993'];
    expect(match('1989', years), 1);
    expect(match('nineteen eighty nine', years), isNull);
  });

  test('falls back to the next alternate', () {
    expect(matchSpokenOption(['hmm well', 'option c'], planets), 2);
    expect(matchSpokenOption(['hmm', 'uh'], planets), isNull);
  });

  test('handles empty input without throwing', () {
    expect(match(''), isNull);
    expect(match('   '), isNull);
    expect(matchSpokenOption([], planets), isNull);
    expect(match('a', []), isNull);
  });

  test('duplicate option texts refuse text but allow letters', () {
    const dupes = ['Paris', 'Paris', 'Rome', 'Oslo'];
    expect(match('paris', dupes), isNull);
    expect(match('b', dupes), 1);
  });
}
