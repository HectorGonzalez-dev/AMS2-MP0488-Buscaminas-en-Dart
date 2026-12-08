import 'dart:math';

import 'tile.dart';

class Board {
  // The board is always 10x10, so no size can be passed in.
  static const int size = 10;

  final List<List<Tile>> tiles;

  // When true, a second board with the mines revealed is drawn as well.
  bool cheatMode = false;

  Board()
    : tiles = List.generate(size, (_) => List.generate(size, (_) => Tile()));

  // TODO: implement the real game actions.
  void reveal(int row, int column) {
    print('TODO: destapar ($row, $column)');
  }

  void toggleFlag(int row, int column) {
    print('TODO: bandera ($row, $column)');
  }

  // Turns the cheat view (mines revealed) on or off.
  void toggleCheat() {
    cheatMode = !cheatMode;
  }

  void spawnMines() {
    List<List<List<int>>> quadrants = _getQuadrants();
    final random = Random();

    for (int i = 0; i < quadrants.length; i++) {
      for (int j = 0; j < 2; j++) {
        final randomIndex = random.nextInt(quadrants[i].length);
        final choosed = quadrants[i].removeAt(randomIndex);

        tiles[choosed[0]][choosed[1]].hasMine = true;
      }
    }
  }

  List<List<List<int>>> _getQuadrants() {
    final int mid = size ~/ 2;
    List<List<List<int>>> quadrantsCoords = [[],[],[],[]];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (r < mid && c < mid) {
          quadrantsCoords[0].add([r,c]);
        } else if (r < mid && c >= mid) {
          quadrantsCoords[1].add([r,c]);
        } else if (r >= mid && c < mid) {
          quadrantsCoords[2].add([r,c]);
        } else {
          quadrantsCoords[3].add([r,c]);
        }
      }
    }

    return quadrantsCoords;
  }

  @override
  String toString() {
    final normal = _render(showMines: false);
    if (!cheatMode) return normal.join('\n') + '\n';

    // With the cheat on, draw a second copy with the mines revealed to the right.
    final cheat = _render(showMines: true);

    final result = StringBuffer();
    for (int i = 0; i < normal.length; i++) {
      result.writeln('${normal[i]}   ${cheat[i]}');
    }
    return result.toString();
  }

  // Builds the board line by line, with or without the mines visible.
  List<String> _render({required bool showMines}) {
    final List<String> lines = [];

    // Column numbers across the top, aligned with the cells below.
    final header = StringBuffer('  ');
    for (int j = 0; j < size; j++) {
      header.write(j.toString().padRight(2));
    }
    lines.add(header.toString());

    for (int i = 0; i < size; i++) {
      // Row letter on the left ('A' for row 0, 'B' for row 1, ...).
      final line = StringBuffer(String.fromCharCode('A'.codeUnitAt(0) + i) + ' ');

      for (int j = 0; j < size; j++) {
        final tile = tiles[i][j];
        if (showMines && tile.hasMine) {
          line.write('* ');
        } else if (!tile.isRevealed) {
          line.write('· ');
        } else {
          line.write('  ');
        }
      }
      lines.add(line.toString());
    }

    return lines;
  }
}
