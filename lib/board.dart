import 'dart:io';

import 'tile.dart';

class Board {
  // The board can never be larger than this.
  static const int maxSize = 10;

  final int rows;
  final int columns;
  late final List<List<Tile>> tiles;

  Board({this.rows = 10, this.columns = 10}) {
    // Refuse oversized boards before creating the tiles.
    if (rows > maxSize || columns > maxSize) {
      print('Error: el tauler no pot ser més gran de $maxSize x $maxSize.');
      exit(1);
    }

    tiles = List.generate(rows, (_) => List.generate(columns, (_) => Tile()));
  }

  // TODO: implement the real game actions.
  void reveal(int row, int column) {
    print('TODO: destapar ($row, $column)');
  }

  void toggleFlag(int row, int column) {
    print('TODO: bandera ($row, $column)');
  }

  void toggleCheat() {
    print('TODO: trampes');
  }

  void spawnTestMines() {

  }

  @override
  String toString() {
    // Two characters of margin so the row letters line up above the cells.
    String result = '  ';

    // Column numbers across the top, aligned with the cells below.
    for (int j = 0; j < columns; j++) {
      result += j.toString().padRight(2);
    }
    result += '\n';

    for (int i = 0; i < rows; i++) {
      // Row letter on the left ('A' for row 0, 'B' for row 1, ...).
      result += String.fromCharCode('A'.codeUnitAt(0) + i) + ' ';

      for (int j = 0; j < columns; j++) {
        if (!tiles[i][j].isRevealed) {
          result += '· ';
        } else {
          result += '  ';
        }
      }
      result += '\n';
    }

    return result;
  }
}
