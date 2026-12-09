import 'dart:collection' show Queue;
import 'dart:io';
import 'dart:math';

import 'package:data/stats.dart';
import 'package:more/more.dart';

const smallExample = [
  '...#..',
  '......',
  'F...F.',
  'L..7..',
  '......',
  '...#..',
];
const largeExample = [
  '..........',
  '.|.F..|...',
  '..|....-..',
  '...L.F-..J',
  'L...#...-.',
  '.....-...|',
  '..7#L..|..',
  '|.........',
  '..||..-.-.',
  '..........',
];
final puzzleInput = File('lib/aoc/2026/dec_09.txt').readAsLinesSync();

const north = Point(0, -1);
const south = Point(0, 1);
const west = Point(-1, 0);
const east = Point(1, 0);

const directions = {
  '|': [north, south],
  '-': [west, east],
  'F': [south, east],
  '7': [south, west],
  'L': [north, east],
  'J': [north, west],
  '.': [north, east, south, west],
};
const times = {'|': 2, '-': 3, 'F': 5, '7': 7, 'L': 11, 'J': 13};

Graph<Point<int>, void> parseInput(List<String> data) {
  final graph = Graph<Point<int>, void>(isDirected: false);
  for (var y = 0; y < data.length; y++) {
    for (var x = 0; x < data[y].length; x++) {
      final offsets = directions[data[y][x]];
      if (offsets == null) continue;
      final source = Point(x, y);
      graph.addVertex(source);
      for (final offset in offsets) {
        final target = source + offset;
        if (target.y.between(0, data.length - 1) &&
            target.x.between(0, data[target.y].length - 1) &&
            (directions[data[target.y][target.x]]?.contains(offset * -1) ??
                false)) {
          graph.addEdge(source, target);
        }
      }
    }
  }
  return graph;
}

Graph<Point<int>, void> inferDirections(Graph<Point<int>, void> graph) {
  final queue = Queue<Point<int>>.of(
    graph.vertices.where((vertex) => graph.degreeOf(vertex) > 2),
  );
  while (queue.isNotEmpty) {
    final vertex = queue.removeFirst();
    if (graph.degreeOf(vertex) == 2) continue;
    final verified = graph
        .neighboursOf(vertex)
        .where((neighbour) => graph.degreeOf(neighbour) == 2)
        .toList();
    if (verified.length == 2) {
      final extra = graph
          .neighboursOf(vertex)
          .where((neighbour) => !verified.contains(neighbour))
          .toList();
      for (final neighbour in extra) {
        graph.removeEdge(vertex, neighbour);
        assert(graph.degreeOf(neighbour) >= 2, 'No valid tile for $neighbour');
        if (graph.degreeOf(neighbour) == 2) {
          queue.addAll(
            graph
                .neighboursOf(neighbour)
                .where((other) => graph.degreeOf(other) > 2),
          );
        }
      }
    }
  }
  return graph;
}

int computeDuration(Graph<Point<int>, void> graph) =>
    graph.vertices.where((vertex) => graph.degreeOf(vertex) == 2).map((vertex) {
      final offsets = graph
          .neighboursOf(vertex)
          .map((neighbour) => neighbour - vertex)
          .toSet();
      final tile = times.keys.singleWhere(
        (tile) => directions[tile]!.every(offsets.contains),
      );
      return times[tile]! * (1 + vertex.y + 1000 * vertex.x);
    }).sum();

int part1(List<String> data) =>
    computeDuration(inferDirections(parseInput(data)));

int part2(List<String> data) {
  final graph = inferDirections(parseInput(data));
  while (true) {
    final unresolved = graph.vertices
        .where((vertex) => graph.degreeOf(vertex) > 2)
        .toList();
    if (unresolved.isEmpty) break;
    var changed = false;
    for (final vertex in unresolved) {
      if (graph.degreeOf(vertex) == 2) continue;
      final verified = graph
          .neighboursOf(vertex)
          .where((neighbour) => graph.degreeOf(neighbour) == 2)
          .toList();
      if (verified.length == 1) {
        var previous = vertex;
        var current = verified.single;
        var length = 2;
        while (graph.degreeOf(current) == 2) {
          final next = graph
              .neighboursOf(current)
              .firstWhere((neighbour) => neighbour != previous);
          previous = current;
          current = next;
          length++;
        }
        if (length < graph.vertices.length &&
            graph.getEdge(vertex, current) != null) {
          graph.removeEdge(vertex, current);
          changed = true;
        }
      }
    }
    assert(changed, 'Could not solve all tiles');
    inferDirections(graph);
  }
  return computeDuration(graph);
}

void main() {
  assert(part1(smallExample) == 290521);
  assert(part1(largeExample) == 1853455);
  assert(part1(puzzleInput) == 7983854902);

  assert(part2(smallExample) == 662985);
  assert(part2(largeExample) == 2663193);
  assert(part2(puzzleInput) == 8670422589);
}
