import 'dart:io';

import 'package:data/stats.dart';

const exampleInput1 = <String>[
  'rgbrgbrgbr',
  '?rv',
  'o??v???y',
  '??bg?v??',
  '??b?????',
  '???',
];
const exampleInput2 = <String>[
  'rro??',
  '?g',
  '?g???',
  '??r?????',
  '??g?',
  '??',
  'yy?v?o',
  '???v',
  'b?g??',
  '?y??v?or',
  '????r?o',
  '??',
  '?????',
  '?r??v?r',
];
final puzzleInput = File('lib/aoc/2026/dec_04.txt').readAsLinesSync();

bool isValidInstructionLength(String barcode, int length) {
  for (var start = 0; start < length; start++) {
    var color = barcode[start];
    for (
      var repeat = start + length;
      repeat < barcode.length;
      repeat += length
    ) {
      if (barcode[repeat] == '?') {
        continue;
      } else if (color == '?') {
        color = barcode[repeat];
      } else if (color != barcode[repeat]) {
        return false;
      }
    }
  }
  return true;
}

int requiredInstructions(String barcode) {
  for (var length = 1; length < barcode.length; length++) {
    if (isValidInstructionLength(barcode, length)) {
      return length;
    }
  }
  return barcode.length;
}

int part1(List<String> data) => data.map(requiredInstructions).sum();

int part2(List<String> data) => requiredInstructions(data.join());

void main() {
  assert(part1(exampleInput1) == 16);
  assert(part1(puzzleInput) == 8117);

  assert(part2(exampleInput2) == 16);
  assert(part2(puzzleInput) == 1898);
}
