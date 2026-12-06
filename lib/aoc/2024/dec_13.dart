import 'dart:io';

import 'package:data/data.dart';

final input = File('lib/aoc/2024/dec_13.txt').readAsStringSync();

final digits = RegExp(r'\d+');
final tokens = Vector.fromList([3, 1], type: DataType.int64);

final machines = input
    .split('\n\n')
    .map(
      (machine) =>
          digits.allMatches(machine).map((value) => int.parse(value.group(0)!)),
    )
    .map(
      (values) => (
        buttons: Matrix.fromPackedColumns(
          2,
          2,
          values.take(4).toList(),
          type: DataType.int64,
        ),
        target: Matrix.fromPackedColumns(
          2,
          1,
          values.skip(4).toList(),
          type: DataType.int64,
        ),
      ),
    )
    .toList();

int run([int offset = 0]) => machines.map((input) {
  final target =
      input.target + Matrix.filled(2, 1, offset, type: DataType.int64);
  final solution = Matrix(
    input.buttons
        .toDoubleMatrix()
        .solve(target.toDoubleMatrix())
        .tensor
        .unaryOperation((value) => value.round(), type: DataType.int64),
  );
  return input.buttons * solution == target
      ? tokens.dot(solution.column(0))
      : 0;
}).sum();

int part1() => run();

int part2() => run(10000000000000);

void main() {
  assert(part1() == 33921);
  assert(part2() == 82261957837868);
}
