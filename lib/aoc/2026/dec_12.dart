import 'dart:io';
import 'dart:math';

import 'package:more/more.dart';

final exampleInput = <String>[
  'Room "T":',
  '',
  '92tt9',
  '2929t',
  'TTt2T',
  'ttt29',
  '99t9t',
  '',
  '##.##',
  '##..#',
  '..#..',
  '#...#',
  '##.##',
  '',
  '',
  'Room "t":',
  '',
  't9tt9',
  '9t2tt',
  't9t9t',
  'tt22t',
  '9tt29',
  '',
  '##.##',
  '##..#',
  '..#..',
  '#..##',
  '##.##',
  '',
  '',
  'Room "9":',
  '',
  '92229',
  'ttt9t',
  't2ttt',
  't9t29',
  '9tt9t',
  '',
  '##.##',
  '###.#',
  '..#..',
  '#.###',
  '##.##',
  '',
  '',
  'Room "2":',
  '',
  '92299',
  '222t2',
  '222t2',
  '9t222',
  '29229',
  '',
  '##.##',
  '#..##',
  '..#..',
  '##..#',
  '##.##',
];
final puzzleInput = File('lib/aoc/2026/dec_12.txt').readAsLinesSync();

typedef Room = ({String name, List<String> recursive, List<String> mundane});
typedef RoomDistances = Map<Side, Map<Side, int>>;
typedef Doorway = ({Point<int> cell, Side side});

List<Room> parseRooms(List<String> data) => data
    .join('\n')
    .split('\n\n\n')
    .map((room) => room.split('\n\n'))
    .map(
      (parts) => (
        name: parts[0].split('"')[1],
        recursive: parts[1].split('\n'),
        mundane: parts[2].split('\n'),
      ),
    )
    .toList();

enum Side(final Point<int> offset) {
  top(Point(0, -1)),
  bottom(Point(0, 1)),
  left(Point(-1, 0)),
  right(Point(1, 0));

  Side get opposite => switch (this) {
    Side.top => Side.bottom,
    Side.bottom => Side.top,
    Side.left => Side.right,
    Side.right => Side.left,
  };
}

// Computes shortest distances for a mundane room from each doorway to each
// other reachable doorway.
RoomDistances mundaneDistances(List<String> grid) {
  final size = grid.length;
  final doorways = {
    Side.top: Point(size ~/ 2, 0),
    Side.bottom: Point(size ~/ 2, size - 1),
    Side.left: Point(0, size ~/ 2),
    Side.right: Point(size - 1, size ~/ 2),
  }.toBiMap();
  assert(doorways.values.every((point) => grid[point.y][point.x] == '.'));
  return {
    for (final from in Side.values)
      from: {
        for (final path in dijkstraSearch<Point<int>>(
          startVertices: [doorways[from]!],
          successorsOf: (point) => Side.values
              .map((side) => point + side.offset)
              .where(
                (other) =>
                    other.x.between(0, size - 1) &&
                    other.y.between(0, size - 1) &&
                    grid[other.y][other.x] == '.',
              ),
          targetPredicate: (point) =>
              doorways.backward.containsKey(point) &&
              doorways.backward[point] != from,
        ))
          doorways.backward[path.target]!: path.edges.length,
      },
  };
}

// Computes shortest distances for a recursive room from each outer middle
// doorway to each other reachable outer middle doorway, using the previous
// expansion level's distances to cross sub-rooms.
RoomDistances recursiveDistances(
  List<String> grid,
  Map<String, RoomDistances> previous,
) {
  final size = grid.length;
  final doorways = <Side, Doorway>{
    Side.top: (cell: Point(size ~/ 2, 0), side: Side.top),
    Side.bottom: (cell: Point(size ~/ 2, size - 1), side: Side.bottom),
    Side.left: (cell: Point(0, size ~/ 2), side: Side.left),
    Side.right: (cell: Point(size - 1, size ~/ 2), side: Side.right),
  }.toBiMap();
  return {
    for (final from in Side.values)
      from: {
        for (final path in dijkstraSearch<Doorway>(
          startVertices: [doorways[from]!],
          successorsOf: (doorway) {
            final (:cell, :side) = doorway;
            final neighbor = cell + side.offset;
            return [
              for (final next in previous[grid[cell.y][cell.x]]![side]!.keys)
                (cell: cell, side: next),
              if (neighbor.x.between(0, size - 1) &&
                  neighbor.y.between(0, size - 1))
                (cell: neighbor, side: side.opposite),
            ];
          },
          edgeCost: (source, target) => source.cell == target.cell
              ? previous[grid[source.cell.y][source.cell.x]]![source
                    .side]![target.side]!
              : 1,
          targetPredicate: (doorway) =>
              doorways.backward.containsKey(doorway) &&
              doorways.backward[doorway] != from,
        ))
          doorways.backward[path.target]!: path.cost.toInt(),
      },
  };
}

int part1(List<String> data, {int expansions = 8}) {
  final rooms = parseRooms(data);
  var distances = rooms.toMap(
    key: (room) => room.name,
    value: (room) => mundaneDistances(room.mundane),
  );
  for (var i = 0; i <= expansions; i++) {
    distances = rooms.toMap(
      key: (room) => room.name,
      value: (room) => recursiveDistances(room.recursive, distances),
    );
  }
  return distances['T']![Side.left]![Side.right]!;
}

void main() {
  assert(part1(exampleInput, expansions: 0) == 40);
  assert(part1(exampleInput) == 19472200);
  assert(part1(puzzleInput) == 1081927349289874);
}
