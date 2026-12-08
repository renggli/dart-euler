import 'dart:io';
import 'dart:math';

import 'package:more/more.dart';

final exampleInput = <String>[
  'Seed: abcde',
  'Password start: 60',
  'Password length: 8',
];
final puzzleInput = File('lib/aoc/2026/dec_08.txt').readAsLinesSync();

({String seed, int start, int length}) parse(List<String> lines) {
  final map = lines
      .map((line) => line.split(': '))
      .toMap(key: (list) => list.first, value: (list) => list.last);
  return (
    seed: map['Seed']!,
    start: int.parse(map['Password start']!),
    length: int.parse(map['Password length']!),
  );
}

String part1(List<String> lines) {
  final (:seed, :start, :length) = parse(lines);
  final current = seed.toList(mutable: true);

  for (var s = 1; current.length < start + length; s++) {
    current.addAll(current.sublist(s - 1, 2 * s - 1).reversed);
  }
  return current.sublist(start - 1, start + length - 1).toString();
}

String part2(List<String> lines, {int offset = 100000000000000}) {
  final (:seed, start: start, :length) = parse(lines);

  int sourceIndex(int i) {
    while (i >= seed.length) {
      // step satisfies `step * (step - 1) / 2 = i - seed.length`
      final step = (0.5 + sqrt(0.25 + 2 * (i - seed.length))).floor();
      // first index written by step
      final stepStart = seed.length + step * (step - 1) ~/ 2;
      // last index copied by step
      final sourceEnd = 2 * step - 2;
      // map the index back to source position
      i = sourceEnd - (i - stepStart);
    }
    return i;
  }

  return Iterable.generate(
    length,
    (i) => seed[sourceIndex(start + i - 1 + offset)],
  ).join();
}

void main() {
  assert(part1(exampleInput) == 'dceacbed');
  assert(part1(puzzleInput) == 'hfdwnrcnqcdwnqhf');

  assert(part2(exampleInput) == 'edebcaac');
  assert(part2(puzzleInput) == 'rchfddcqnrchfnwd');
}
