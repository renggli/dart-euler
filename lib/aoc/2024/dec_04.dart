import 'dart:io';
import 'dart:math';

import 'package:data/data.dart';

final input = File('lib/aoc/2024/dec_04.txt').readAsStringSync();
final grid = Matrix.fromString(
  input,
  columnSplitter: '',
  type: DataType.string,
);

int part1() {
  const word = 'XMAS';
  const directions = [
    Point(-1, -1),
    Point(-1, 0),
    Point(-1, 1),
    Point(0, -1),
    Point(0, 1),
    Point(1, -1),
    Point(1, 0),
    Point(1, 1),
  ];

  var found = 0;
  for (final direction in directions) {
    for (final (row: r, column: c, value: _) in grid.rowMajor) {
      var point = Point(r, c);
      final letters = <String>[];
      for (var l = 0; l < word.length; l++) {
        if (!grid.isWithinBounds(point.x, point.y)) break;
        letters.add(grid.getUnchecked(point.x, point.y));
        point += direction;
      }
      if (letters.join() == word) {
        found++;
      }
    }
  }
  return found;
}

int part2() {
  const words = ['MAS', 'SAM'];
  const directions = [
    Point(-1, -1),
    Point(0, 0),
    Point(1, 1),
    Point(1, -1),
    Point(0, 0),
    Point(-1, 1),
  ];

  var found = 0;
  for (var r = 1; r < grid.rowCount - 1; r++) {
    for (var c = 1; c < grid.columnCount - 1; c++) {
      final letters = <String>[];
      for (final direction in directions) {
        letters.add(grid.getUnchecked(r + direction.x, c + direction.y));
      }
      final word = letters.join();
      if (words.contains(word.substring(0, 3)) &&
          words.contains(word.substring(3, 6))) {
        found++;
      }
    }
  }
  return found;
}

void main() {
  assert(part1() == 2603);
  assert(part2() == 1965);
}
