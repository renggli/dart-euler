import 'dart:ffi';
import 'dart:io';
import 'dart:math';

import 'package:more/more.dart' hide Match;
import 'package:z3/z3.dart' as z3;

const exampleInputs = [
  'A is at 10606,13707',
  'B is +17,-161 from A',
  'C is -91,+60 from D',
  'E is at 10379,13888',
  'G is +0,-0 from H',
  'SHOVEL is between F and C',
  'F is at 9960,13817',
  'D is between E and B',
];
final puzzleInputs = File('lib/aoc/2026/dec_07.txt').readAsLinesSync();

// Item classes
sealed class Item(final String target);

class Absolute(super.target, final Point<int> point) extends Item;

class Relative(super.target, final String source, final Point<int> offset)
    extends Item;

class Between(super.target, final String a, final String b) extends Item;

// Item parsers
final matchers = <({RegExp regexp, Item Function(Match) action})>[
  (
    regexp: RegExp(r'^([A-Z]+) is at (\d+),(\d+)$'),
    action: (match) =>
        Absolute(match[1]!, Point(int.parse(match[2]!), int.parse(match[3]!))),
  ),
  (
    regexp: RegExp(r'^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)$'),
    action: (match) => Relative(
      match[1]!,
      match[4]!,
      Point(int.parse(match[2]!), int.parse(match[3]!)),
    ),
  ),
  (
    regexp: RegExp(r'^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$'),
    action: (match) => Between(match[1]!, match[2]!, match[3]!),
  ),
];

List<Item> parse(List<String> lines) => lines
    .map(
      (line) => matchers
          .map(
            (matcher) =>
                matcher.regexp.matchAsPrefix(line)?.also(matcher.action),
          )
          .firstWhere((item) => item != null)!,
    )
    .toList();

// Direct solution
Point<int> solveDirect(List<String> lines, String key) {
  final items = <String, Item>{
    for (final item in parse(lines)) item.target: item,
  };
  Point<int> solve(String key) {
    switch (items[key]!) {
      case Absolute(:final point):
        return point;
      case Relative(:final source, :final offset):
        return solve(source) + offset;
      case Between(:final a, :final b):
        final ar = solve(a), br = solve(b);
        return Point((ar.x + br.x) ~/ 2, (ar.y + br.y) ~/ 2);
    }
  }

  return solve(key);
}

// Solution using Z3
Point<int> solveZ3(List<String> lines, String target) {
  z3.libz3Override = DynamicLibrary.open('/opt/homebrew/lib/libz3.dylib');
  final solver = z3.solver();
  final xs = <String, z3.Expr>{};
  final ys = <String, z3.Expr>{};
  z3.Expr xOf(String k) =>
      xs.putIfAbsent(k, () => z3.constVar('${k}_x', z3.realSort));
  z3.Expr yOf(String k) =>
      ys.putIfAbsent(k, () => z3.constVar('${k}_y', z3.realSort));

  for (final item in parse(lines)) {
    switch (item) {
      case Absolute(:final target, :final point):
        solver.add(z3.eq(xOf(target), z3.$(point.x)));
        solver.add(z3.eq(yOf(target), z3.$(point.y)));
      case Relative(:final target, :final source, :final offset):
        solver.add(z3.eq(xOf(target), xOf(source) + z3.$(offset.x)));
        solver.add(z3.eq(yOf(target), yOf(source) + z3.$(offset.y)));
      case Between(:final target, :final a, :final b):
        solver.add(z3.eq(xOf(target), (xOf(a) + xOf(b)) / z3.$(2)));
        solver.add(z3.eq(yOf(target), (yOf(a) + yOf(b)) / z3.$(2)));
    }
  }

  assert(solver.check() == true, solver.getReasonUnknown());
  final model = solver.getModel();
  return Point(
    model.eval(xOf(target))!.toInt(),
    model.eval(yOf(target))!.toInt(),
  );
}

void main() {
  assert(solveDirect(exampleInputs, 'SHOVEL') == const Point(10185, 13797));
  assert(solveDirect(puzzleInputs, 'SHOVEL') == const Point(14998, 12951));

  assert(solveZ3(exampleInputs, 'SHOVEL') == const Point(10185, 13797));
  assert(solveZ3(puzzleInputs, 'SHOVEL') == const Point(14998, 12951));
  assert(solveZ3(puzzleInputs, 'X') == const Point(17145, 11085));
}
