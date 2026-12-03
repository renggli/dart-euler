import 'dart:io';

final exampleInputs1 = [
  (
    data: [
      '#...#', // 1
      '.....',
      '.....',
      '.....',
      '#...#',
    ],
    squares: 1,
  ),
  (
    data: [
      '.#..#', // 2
      '.....',
      '.....',
      '.#..#',
    ],
    squares: 1,
  ),
  (
    data: [
      '.....', // 3
      '.....',
      '.##..',
      '.##..',
      '.....',
    ],
    squares: 1,
  ),
  (
    data: [
      '#.###', // 4
      '.##.#',
      '##.##',
      '.#.#.',
      '.##.#',
    ],
    squares: 1,
  ),
  (
    data: [
      '#..#', //
      '.##.',
      '.##.',
      '#..#',
    ],
    squares: 2,
  ),
  (
    data: [
      '#...#', //
      '.....',
      '..#.#',
      '.....',
      '#.#.#',
    ],
    squares: 2,
  ),
  (
    data: [
      '#...#..', //
      '.......',
      '..#...#',
      '.......',
      '#...#..',
      '.......',
      '..#...#',
    ],
    squares: 2,
  ),
  (
    data: [
      '.##..', //
      '.##.#',
      '.....',
      '#.##.',
      '..##.',
    ],
    squares: 2,
  ),
  (
    data: [
      '#.#.#', //
      '.....',
      '#.#.#',
      '.....',
      '#.#.#',
    ],
    squares: 5,
  ),
  (
    data: [
      '#####', //
      '#####',
      '#####',
      '#####',
      '#####',
    ],
    squares: 30,
  ),
];
final exampleInputs2 = [
  (
    data: [
      '#...#', //
      '.....',
      '.....',
      '.....',
      '#...#',
    ],
    squares: 1,
  ),
  (
    data: [
      '.#...', //
      '....#',
      '.....',
      '#....',
      '...#.',
    ],
    squares: 1,
  ),
  (
    data: [
      '..#..', //
      '.....',
      '#...#',
      '.....',
      '..#..',
    ],
    squares: 1,
  ),
  (
    data: [
      '....#..', //
      '.......',
      '#......',
      '.......',
      '......#',
      '.......',
      '..#....',
    ],
    squares: 1,
  ),
  (
    data: [
      '#..#..#', //
      '.......',
      '.......',
      '#..#..#',
      '.......',
      '.......',
      '#..#..#',
    ],
    squares: 6,
  ),
  (
    data: [
      '..#....', //
      '....#..',
      '.#....#',
      '...#...',
      '#....#.',
      '..#....',
      '....#..',
    ],
    squares: 6,
  ),
  (
    data: [
      '#.###', //
      '.##.#',
      '##.##',
      '.#.#.',
      '.##.#',
    ],
    squares: 5,
  ),
  (
    data: [
      '#######', //
      '#######',
      '#######',
      '#######',
      '#######',
      '#######',
      '#######',
    ],
    squares: 196,
  ),
];
final puzzleInput = File('lib/aoc/2026/dec_03.txt').readAsLinesSync();

int part1(List<String> data) {
  var count = 0;
  for (var r1 = 0; r1 < data.length; r1++) {
    for (var c1 = 0; c1 < data[r1].length; c1++) {
      if (data[r1][c1] != '#') continue;
      for (var d = 1; r1 + d < data.length && c1 + d < data[r1].length; d++) {
        if (data[r1 + d][c1 + d] == '#' &&
            data[r1][c1 + d] == '#' &&
            data[r1 + d][c1] == '#') {
          count++;
        }
      }
    }
  }
  return count;
}

int part2(List<String> data) {
  var count = 0;
  for (var r1 = 0; r1 < data.length; r1++) {
    for (var c1 = 0; c1 < data[r1].length; c1++) {
      if (data[r1][c1] != '#') continue;
      for (var r2 = r1; r2 < data.length; r2++) {
        final dr = r2 - r1;
        if (c1 - dr < 0) break;
        for (var c2 = c1 + 1; c2 < data[r2].length; c2++) {
          final dc = c2 - c1;
          if (r2 + dc >= data.length) break;
          if (data[r2][c2] == '#' &&
              data[r2 + dc][c2 - dr] == '#' &&
              data[r1 + dc][c1 - dr] == '#') {
            count++;
          }
        }
      }
    }
  }
  return count;
}

void main() {
  for (final example in exampleInputs1) {
    assert(part1(example.data) == example.squares);
  }
  assert(part1(puzzleInput) == 279);

  for (final example in exampleInputs2) {
    assert(part2(example.data) == example.squares);
  }
  assert(part2(puzzleInput) == 1110);
}
