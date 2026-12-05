import 'dart:io';

import 'package:data/data.dart';
import 'package:petitparser/petitparser.dart';

const exampleInput = '[9] [*9] [/2] [1->9] [oct] [bksp]';
final puzzleInput = File('lib/aoc/2026/dec_05.txt').readAsStringSync();

final digitParser = digit().plusString().map(int.parse);
final buttonParser = [
  // When pressed, removes the rightmost digit of the displayed value.
  string('bksp').constant((int input) => input ~/ 10),
  // When pressed, replaces the displayed value with the digits of its octal representation.
  string('oct').constant((int input) => int.parse(input.toRadixString(8))),
  // [A->B]: When pressed, replaces all instances of A in the displayed value with B.
  seq3(digitParser, string('->'), digitParser).map3(
    (a, _, b) =>
        (int i) => int.parse('$i'.replaceAll('$a', '$b')),
  ),
  // [/A]: When pressed, divides the displayed value by A, rounded down.
  seq2(char('/'), digitParser).map2(
    (_, a) =>
        (int i) => i ~/ a,
  ),
  // [*A]: When pressed, multiplies the displayed value by A.
  seq2(char('*'), digitParser).map2(
    (_, a) =>
        (int i) => i * a,
  ),
  // [A]: When pressed, appends A to the displayed value.
  digitParser.map(
    (a) =>
        (int i) => 10 * i + a,
  ),
].toChoiceParser().skip(before: char('['), after: char(']'));
final buttonsParser = buttonParser
    .starSeparated(whitespace())
    .map((list) => list.elements)
    .trim()
    .end();

int part1(String input) {
  final buttons = buttonsParser.parse(input).value;
  final seen = <int>{0};
  var next = <int>[0];
  for (var i = 0; i < 3; i++) {
    final nextFrontier = <int>[];
    for (final current in next) {
      for (final button in buttons) {
        final next = button(current);
        if (seen.add(next)) {
          nextFrontier.add(next);
        }
      }
    }
    next = nextFrontier;
  }
  return seen.sum();
}

int part2(String input) {
  final buttons = buttonsParser.parse(input).value;
  final seen = <int>{0};
  final todo = <int>[0];
  while (todo.isNotEmpty) {
    final current = todo.removeLast();
    for (final button in buttons) {
      final next = button(current);
      if (next < 10000 && seen.add(next)) {
        todo.add(next);
      }
    }
  }
  return seen.sum();
}

void main() {
  assert(part1(exampleInput) == 4268);
  assert(part1(puzzleInput) == 17925);

  assert(part2(exampleInput) == 35332647);
  assert(part2(puzzleInput) == 41404222);
}
