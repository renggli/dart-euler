import 'dart:io';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:more/more.dart';

final exampleInput = <String>[
  '###################',
  '#@#...#@....#@....#',
  '#.#.#.#.###.#.#####',
  '#...#.#.#.#.#.#...#',
  '#.#####.#.#.#.#.#.#',
  '#....S#...#S#...#S#',
  '###################',
  '',
  '#########################',
  '#@..#.#@....#@..#.#@....#',
  '#.###.#.#####.#.#.#####.#',
  '#.....#.#...#.#.#.#.#...#',
  '#####.#.#.###.###.#.#.###',
  '#....S#....S#....S#....S#',
  '#########################',
  '',
  '#########################',
  '#@..#...#@....#.#@......#',
  '#.#.#.#.#.#####.#.#.#####',
  '#.#...#.#.#.....#.#.....#',
  '#.#######.#.###.#.#####.#',
  '#...#...#.#...#.#.#...#.#',
  '#.#.#.###.###.#.#.###.#.#',
  '#.#....S#.....#S#...#..S#',
  '#########################',
].join('\n');
final puzzleInput = File('lib/aoc/2026/dec_10.txt').readAsStringSync();

const directions = [Point(0, -1), Point(0, 1), Point(-1, 0), Point(1, 0)];

({
  Graph<Point<int>, Point<int>> graph,
  List<Point<int>> robots,
  List<Point<int>> shelters,
})
buildGraph(String input) {
  final graph = Graph<Point<int>, Point<int>>(isDirected: false);
  final robots = <Point<int>>[];
  final shelters = <Point<int>>[];
  final rows = input.split('\n');
  for (var r = 0; r < rows.length; r++) {
    final row = rows[r];
    for (var c = 0; c < row.length; c++) {
      final cell = row[c];
      if (cell == '#') continue;
      final point = Point(c, r);
      if (cell == '@') robots.add(point);
      if (cell == 'S') shelters.add(point);
      graph.addVertex(point);
      for (final direction in directions) {
        final other = point + direction;
        if (other.x.between(0, row.length - 1) &&
            other.y.between(0, rows.length - 1) &&
            rows[other.y][other.x] != '#') {
          graph.addEdge(point, other, value: direction);
        }
      }
    }
  }
  return (graph: graph, robots: robots, shelters: shelters);
}

int part1(String data) {
  var result = 1;
  for (final region in data.trim().split('\n\n')) {
    final (:graph, :robots, :shelters) = buildGraph(region);
    var length = 0;
    for (var i = 0; i < robots.length; i++) {
      final path = graph.shortestPath(robots[i], shelters[i])!;
      length += path.edges.length;
    }
    result *= length;
  }
  return result;
}

int part2(String data) {
  var result = 1;
  for (final region in data.trim().split('\n\n')) {
    final (:graph, :robots, :shelters) = buildGraph(region);
    final source = State(robots);
    final target = State(shelters);
    final fw = graph.allShortestPaths();
    final search = aStarSearch<State>(
      startVertices: [source],
      targetPredicate: (state) => state == target,
      successorsOf: (state) => directions
          .map(
            (direction) => State(
              state.robots.map((robot) {
                final point = robot + direction;
                return graph.containsVertex(point) ? point : robot;
              }).toList(),
            ),
          )
          .where((other) => other != state),
      costEstimate: (state) => 0
          .to(robots.length)
          .map((i) => fw.distance(state.robots[i], shelters[i]))
          .max,
    );
    result *= search.first.edges.length;
  }
  return result;
}

class State extends Object {
  final List<Point<int>> robots;

  new(this.robots);

  @override
  bool operator ==(Object other) =>
      other is State &&
      const ListEquality<Point<int>>().equals(robots, other.robots);

  @override
  int get hashCode => const ListEquality<Point<int>>().hash(robots);
}

void main() {
  assert(part1(exampleInput) == 48384);
  assert(part1(puzzleInput) == 33525596160);
  assert(part2(exampleInput) == 11424);
  assert(part2(puzzleInput) == 620928000);
}
