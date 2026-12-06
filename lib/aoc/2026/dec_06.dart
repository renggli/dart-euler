import 'dart:io';
import 'dart:math';

import 'package:more/more.dart';

const exampleInput = [
  '7-8',
  '6-9,8',
  '1-4,6',
  '5-7,6,2',
  '9-2,4',
  '3-1',
  '8-3',
];
const exampleAnchors = {
  '1': Point(11, 20),
  '2': Point(10, 22),
  '3': Point(12, 20),
};

final puzzleInput = File('lib/aoc/2026/dec_06.txt').readAsLinesSync();
const puzzleAnchors = {
  '1': Point(47, 30),
  '2': Point(29, 59),
  '3': Point(56, 35),
};

(String, Point<int>) solve(
  List<String> data,
  Map<String, Point<int>> anchors,
  String target,
) {
  final graph = Graph<String, void>(isDirected: false);
  for (final line in data) {
    final [source, rest] = line.split('-');
    final targets = rest.split(',');
    for (final target in targets) {
      graph.addEdge(source, target);
    }
  }

  final side = sqrt(graph.vertices.length).truncate() - 1;
  final corners = graph.vertices.where((vertex) => graph.degreeOf(vertex) == 2);
  final distances = {
    for (final corner in corners)
      corner: {
        for (final path in graph.shortestPathAll(corner))
          path.target: path.values.length,
      },
  };

  for (final first in corners) {
    for (final second in corners) {
      if (distances[first]![second] != side) continue;

      Point<int> localCoord(String v) {
        final dOrigin = distances[first]![v]!;
        final dXCorner = distances[second]![v]!;
        return Point(
          (dOrigin - dXCorner + side) ~/ 2,
          (dOrigin + dXCorner - side) ~/ 2,
        );
      }

      final shift = anchors['1']! - localCoord('1');
      final matches = anchors.entries.every(
        (anchor) => localCoord(anchor.key) + shift == anchor.value,
      );
      if (matches) {
        final middle = Point(side ~/ 2, side ~/ 2);
        final center = graph.vertices.singleWhere(
          (v) => localCoord(v) == middle,
        );
        return (center, localCoord(target) + shift);
      }
    }
  }

  throw StateError('Invalid input');
}

void main() {
  final (exampleNode, examplePoint) = solve(exampleInput, exampleAnchors, '7');
  assert(exampleNode == '6');
  assert(examplePoint == const Point(12, 22));

  final (puzzleNode, puzzlePoint) = solve(puzzleInput, puzzleAnchors, '2026');
  assert(puzzleNode == '1625');
  assert(puzzlePoint == const Point(27, 54));
}
