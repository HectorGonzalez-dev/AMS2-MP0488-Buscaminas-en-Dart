import 'dart:math';

import 'tile.dart';

class Board {
  // The board is always 10x10, so no size can be passed in.
  static const int size = 10;

  final List<List<Tile>> tiles;

  // When true, a second board with the mines revealed is drawn as well.
  bool cheatMode = false;

  // When true, the game is over and main should stop the loop.
  bool gameOver = false;

  // True when every tile without a mine has been revealed.
  bool get hasWon => tiles.every(
    (row) => row.every((tile) => tile.hasMine || tile.isRevealed),
  );

  // True while no tile has been revealed yet, so the first play is always safe.
  bool get isFirstPlay =>
      tiles.every((row) => row.every((tile) => !tile.isRevealed));

  Board()
    : tiles = List.generate(size, (_) => List.generate(size, (_) => Tile()));

  void reveal(int row, int column, bool isFirstPlay, bool isFromUser) {
    final tile = tiles[row][column];

    // Already open: nothing to do.
    if (tile.isRevealed) return;

    // Flags only protect tiles from the recursive cascade. A direct command
    // opens the tile anyway, even if the player had flagged it.
    if (tile.isFlagged && !isFromUser) return;

    // Opening a flagged tile explicitly takes the flag off.
    tile.isFlagged = false;

    if (tile.hasMine) {
      if (isFirstPlay) {
        // Never explode on the first play: move the mine to another free
        // tile of the same quadrant, then carry on revealing this one.
        final freeTile = _getFreeFromQuadrant(row, column);
        tiles[freeTile[0]][freeTile[1]].hasMine = true;
        tile.hasMine = false;
      } else if (isFromUser) {
        // The player opened a mine: the game ends and main prints the
        // result under the final board (see toString).
        gameOver = true;
        return;
      } else {
        // A cascade walked into a mine: stop here without exploding.
        return;
      }
    }

    tile.isRevealed = true;
    tile.adjacentMines = _checkAdjacents(row, column);

    // Only tiles without adjacent mines spread to their neighbours.
    if (tile.adjacentMines > 0) return;

    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        // Saltar la propia casilla
        if (dr == 0 && dc == 0) continue;

        final int nr = row + dr;
        final int nc = column + dc;

        if (nr >= 0 && nr < size && nc >= 0 && nc < size) {
          reveal(nr, nc, false, false);
        }
      }
    }
  }

  // Counts how many mines are in the 8 tiles around the given one.
  int _checkAdjacents(int row, int column) {
    int count = 0;

    for (int r = row - 1; r <= row + 1; r++) {
      for (int c = column - 1; c <= column + 1; c++) {
        // Skip the tile itself and any position off the board.
        if ((r == row && c == column) ||
            r < 0 ||
            r >= size ||
            c < 0 ||
            c >= size) {
          continue;
        }

        if (tiles[r][c].hasMine) count++;
      }
    }

    return count;
  }

  // Picks a random tile without a mine from the quadrant that contains
  // (row, column) and returns it as [row, column]. Quadrants follow the
  // ones from _getQuadrants().
  List<int> _getFreeFromQuadrant(int row, int column) {
    final int mid = size ~/ 2;
    // 0 = top-left, 1 = top-right, 2 = bottom-left, 3 = bottom-right.
    final int quadrantIndex = (row < mid ? 0 : 2) + (column < mid ? 0 : 1);

    final List<List<int>> free = _getQuadrants()[quadrantIndex]
        .where((coord) => !tiles[coord[0]][coord[1]].hasMine)
        .toList();

    return free[Random().nextInt(free.length)];
  }

  // Puts or removes a flag on a hidden tile.
  void toggleFlag(int row, int column) {
    final tile = tiles[row][column];

    // A revealed tile can't be flagged, so tell the player and do nothing.
    if (tile.isRevealed) {
      print('No pots posar una bandera en una casella destapada.');
      return;
    }

    tile.isFlagged = !tile.isFlagged;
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
    List<List<List<int>>> quadrantsCoords = [[], [], [], []];

    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (r < mid && c < mid) {
          quadrantsCoords[0].add([r, c]);
        } else if (r < mid && c >= mid) {
          quadrantsCoords[1].add([r, c]);
        } else if (r >= mid && c < mid) {
          quadrantsCoords[2].add([r, c]);
        } else {
          quadrantsCoords[3].add([r, c]);
        }
      }
    }

    return quadrantsCoords;
  }

  @override
  String toString() {
    // Game over: draw a single board with every mine visible.
    if (gameOver) return _render(showMines: true).join('\n') + '\n';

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
      final line = StringBuffer(
        String.fromCharCode('A'.codeUnitAt(0) + i) + ' ',
      );

      for (int j = 0; j < size; j++) {
        final tile = tiles[i][j];
        if (showMines && tile.hasMine) {
          line.write('* ');
        } else if (tile.isFlagged) {
          line.write('# ');
        } else if (!tile.isRevealed) {
          line.write('· ');
        } else if (tile.adjacentMines > 0) {
          // Revealed tile next to at least one mine: show the count.
          line.write('${tile.adjacentMines} ');
        } else {
          line.write('  ');
        }
      }
      lines.add(line.toString());
    }

    return lines;
  }
}
