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

  void spawnTestMines() {
    tiles[1][1].hasMine = true;
    tiles[4][3].hasMine = true;

    tiles[6][2].hasMine = true;
    tiles[9][4].hasMine = true;

    tiles[2][6].hasMine = true;
    tiles[4][9].hasMine = true;

    tiles[7][7].hasMine = true;
    tiles[9][9].hasMine = true;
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
