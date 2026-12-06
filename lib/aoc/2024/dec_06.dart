import 'dart:io';
import 'dart:math';

import 'package:data/data.dart';
import 'package:more/more.dart';

const dirs = <Point<int>>[Point(-1, 0), Point(0, 1), Point(1, 0), Point(0, -1)];

final input = File('lib/aoc/2024/dec_06.txt').readAsStringSync();
final grid = Matrix.fromString(
  input,
  columnSplitter: '',
  type: DataType.string,
);
final start = grid.rowMajor
    .singleWhere((cell) => cell.value == '^')
    .also((cell) => Point(cell.row, cell.column));

ListMultimap<Point<int>, int>? run({
  Point<int> obstacle = const Point(-1, -1),
}) {
  var point = start;
  var dir = 0;
  final seen = ListMultimap<Point<int>, int>();
  while (grid.isWithinBounds(point.x, point.y)) {
    if (grid.getUnchecked(point.x, point.y) == '#' || point == obstacle) {
      point -= dirs[dir];
      dir = (dir + 1) % dirs.length;
    } else {
      if (seen.containsEntry(point, dir)) return null; // looping
      seen.add(point, dir);
    }
    point += dirs[dir];
  }
  return seen;
}

int part1() => run()!.keys.length;
int part2() => run()!.keys.count((point) => run(obstacle: point) == null);

void main() {
  assert(part1() == 5269);
  assert(part2() == 1957);
}
