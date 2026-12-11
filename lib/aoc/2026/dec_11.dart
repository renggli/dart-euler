import 'dart:io';
import 'dart:math';

import 'package:more/more.dart';
import 'package:petitparser/petitparser.dart';

final exampleInput = <String>[
  'acc = acc + 48 if acc < 460',
  'acc = 1538 - acc',
  'acc = 2109 - acc if acc > 1055',
  'acc = acc + 513',
  'acc = acc + -8 if acc > 1554',
  'acc = 3937 - acc',
  'acc = 4773 - acc if acc > 2385',
  'acc = acc + 1 if acc > 2380',
  'acc = 4765 - acc if acc < 2382',
  'acc = acc + -1 if acc < 2384',
  'acc = 4769 - acc if acc < 2385',
  'acc = acc + -359',
];
final puzzleInput = File('lib/aoc/2026/dec_11.txt').readAsLinesSync();

// Parser
final pReg = string('acc').trim();
final pNumber = seq2(
  char('-').optional(),
  digit().plus(),
).flatten().trim().map(int.parse);
final pAdd = seq5(
  pReg,
  char('=').trim(),
  pReg,
  char('+').trim(),
  pNumber,
).map5((_, _, _, _, number) => Add(number));
final pSub = seq5(
  pReg,
  char('=').trim(),
  pNumber,
  char('-').trim(),
  pReg,
).map5((_, _, number, _, _) => Sub(number));
final pComp = seq4(
  string('if').trim(),
  pReg,
  pattern('<>').trim(),
  pNumber,
).map4((_, _, op, number) => (op: op, number: number));
final pCommand = seq2([pAdd, pSub].toChoiceParser(), pComp.optional()).map2(
  (term, comp) => comp == null
      ? term
      : (comp.op == '<' ? Less(term, comp.number) : More(term, comp.number)),
);
final pParser = pCommand.end();

// AST
sealed class Instr() {
  int run(int acc);
  List<Interval<int>> back(Interval<int> interval);
}

final class Add(final int number) extends Instr {
  @override
  int run(int acc) => acc + number;

  @override
  List<Interval<int>> back(Interval<int> interval) => [
    Interval(interval.lower - number, interval.upper - number),
  ];
}

final class Sub(final int number) extends Instr {
  @override
  int run(int acc) => number - acc;

  @override
  List<Interval<int>> back(Interval<int> interval) => [
    Interval(number - interval.upper, number - interval.lower),
  ];
}

final class Less(final Instr instr, final int number) extends Instr {
  @override
  int run(int acc) => acc < number ? instr.run(acc) : acc;

  @override
  List<Interval<int>> back(Interval<int> interval) => [
    if (interval.upper >= number)
      Interval(max(interval.lower, number), interval.upper),
    for (final taken in instr.back(interval))
      if (taken.lower < number)
        Interval(taken.lower, min(taken.upper, number - 1)),
  ];
}

final class More(final Instr instr, final int number) extends Instr {
  @override
  int run(int acc) => acc > number ? instr.run(acc) : acc;

  @override
  List<Interval<int>> back(Interval<int> interval) => [
    if (interval.lower <= number)
      Interval(interval.lower, min(interval.upper, number)),
    for (final taken in instr.back(interval))
      if (taken.upper > number)
        Interval(max(taken.lower, number + 1), taken.upper),
  ];
}

List<Instr> parse(List<String> inputs) =>
    inputs.map((input) => pParser.parse(input).value).toList();

int part1(List<String> data) =>
    parse(data).fold(2026, (acc, instr) => instr.run(acc));

int part2(List<String> data) => parse(data).reversed
    .fold<List<Interval<int>>>(
      [Interval(2026)],
      (intervals, instr) => intervals
          .expand(instr.back)
          .unionAll(adjacent: (lower, upper) => lower.upper + 1 == upper.lower),
    )
    .fold(0, (sum, interval) => sum + interval.upper - interval.lower + 1);

void main() {
  assert(part1(exampleInput) == 3545);
  assert(part1(puzzleInput) == 1997740);
  assert(part2(exampleInput) == 40);
  assert(part2(puzzleInput) == 217035305109676);
}
