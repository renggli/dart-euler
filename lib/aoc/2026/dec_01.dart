import 'dart:io';

import 'package:collection/collection.dart';
import 'package:data/stats.dart';
import 'package:more/more.dart';

final exampleInput = <String>[
  '57',
  '57',
  '55',
  '57',
  '76',
  '78',
  '57',
  '45',
  '43',
  '78',
  '43',
  '76',
  '43',
  '78',
  '57',
  '45',
  '57',
  '76',
  '43',
  '43',
  '76',
];
final puzzleInput = File('lib/aoc/2026/dec_01.txt').readAsLinesSync();

int top3product(List<String> data, Comparator<int> comparator) => data
    .toMultiset()
    .entrySet
    .sortedByCompare((entry) => entry.value, comparator)
    .take(3)
    .map((entry) => int.parse(entry.key))
    .product();

int part1(List<String> data) => top3product(data, reverseCompare);

int part2(List<String> data) => top3product(data, naturalCompare);

void main() {
  assert(part1(exampleInput) == 186276);
  assert(part1(puzzleInput) == 50516100);

  assert(part2(exampleInput) == 193050);
  assert(part2(puzzleInput) == 65444400);
}
