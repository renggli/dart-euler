import 'dart:io';

import 'package:more/more.dart';

const pattern = 'roygbv';

final puzzleInput = File('lib/aoc/2026/dec_02.txt').readAsStringSync().trim();

int part1(String program) {
  var pos = 0;
  var dist = 0;
  for (final color in program.toList()) {
    final next = pattern.indexOf(color);
    dist += (next - pos - 1) % pattern.length + 1;
    pos = next;
  }
  return dist;
}

int part2(String program) {
  final remaining = program.toList().toMultiset();
  var pos = 0;
  var dist = 0;
  while (remaining.isNotEmpty) {
    for (var d = pattern.length; d >= 1; d--) {
      final next = (pos + d) % pattern.length;
      if (remaining.contains(pattern[next])) {
        remaining.remove(pattern[next]);
        dist += d;
        pos = next;
        break;
      }
    }
  }
  return dist;
}

void main() {
  assert(part1('obbvb') == 16);
  assert(part1('roygbv') == 11);
  assert(part1('vbgyor') == 30);
  assert(part1('vvvvvv') == 35);
  assert(part1(puzzleInput) == 3362);

  assert(part2('rybryb') == 32);
  assert(part2('vrvbvg') == 33);
  assert(part2('groovyyoyo') == 55);
  assert(part2('roygbvroygbvroygbv') == 103);
  assert(part2(puzzleInput) == 5509);
}
