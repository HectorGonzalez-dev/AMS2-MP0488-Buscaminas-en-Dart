import 'dart:io';

import 'package:buscaminas/board.dart';

// Accepted aliases for the special commands (Catalan and English).
const helpWords = {'help', 'ajuda'};
const cheatWords = {'cheat', 'trampes'};
const flagWords = {'flag', 'bandera'};

void main() {
  // The board is always 10x10.
  final board = Board();
  board.spawnMines();

  // Main game loop: show the board, read a command, apply it, repeat.
  // Help is deferred so it appears under the board on the next turn.
  bool pendingHelp = false;

  // Tries made by the player so far (flags, cheats and help don't count).
  int moves = 0;

  while (true) {
    print(board);

    // A revealed mine ends the game; show the final board and the result.
    if (board.gameOver) {
      print('Has perdut!');
      print('Número de tirades: $moves');
      break;
    }

    // Every safe tile is open: the player wins and the program ends.
    if (board.hasWon) {
      print('Has guanyat!');
      break;
    }

    // Show the help requested on the previous turn, under the board.
    if (pendingHelp) {
      printHelp();
      pendingHelp = false;
    }

    stdout.write('Escriu una comanda: ');

    // End of input (e.g. Ctrl+D) closes the game.
    final input = stdin.readLineSync();
    if (input == null) break;

    // Normalise the input and ignore blank lines.
    final trimmed = input.trim().toLowerCase();
    if (trimmed.isEmpty) continue;

    // Split "b2" or "e1 flag" into the coordinate plus optional argument.
    // Splitting on whitespace keeps extra spaces or tabs harmless.
    final parts = trimmed.split(RegExp(r'\s+'));
    final first = parts.first;

    // "help" / "ajuda": show the command list under the next board.
    if (helpWords.contains(first)) {
      pendingHelp = true;
      continue;
    }

    // "cheat" / "trampes": show or hide the mines.
    if (cheatWords.contains(first)) {
      board.toggleCheat();
      continue;
    }

    // Anything else must be a coordinate such as "B2".
    final coords = parseCoordinates(first);
    if (coords == null) {
      print('Comanda no vàlida. Escriu "help".');
      continue;
    }

    final row = coords[0];
    final column = coords[1];

    // Reject coordinates that fall outside the board.
    // Digits are always non-negative, so only the upper bounds matter.
    if (row >= Board.size || column >= Board.size) {
      print('Fora del tauler.');
      continue;
    }

    // A second word, if present, may ask to flag the tile instead of revealing it.
    final wantsFlag = parts.length == 2 && flagWords.contains(parts[1]);

    if (parts.length == 1) {
      // Selecting a cell counts as a try; the board decides about first play.
      moves++;
      board.reveal(row, column, board.isFirstPlay, true);
    } else if (wantsFlag) {
      board.toggleFlag(row, column);
    } else {
      print('Comanda no vàlida.');
    }
  }
}

/// Converts a token like "B2" into `[row, column]` (zero-based), or `null`
/// when the token is not a valid coordinate.
List<int>? parseCoordinates(String token) {
  final text = token.trim().toUpperCase();
  // A coordinate is one letter followed by any number of digits (e.g. "B2").
  // Digits that are too large simply fall outside the board later on.
  if (!RegExp(r'^[A-Z][0-9]+$').hasMatch(text)) return null;

  // 'A' becomes row 0, 'B' row 1, and so on.
  final row = text.codeUnitAt(0) - 'A'.codeUnitAt(0);

  // tryParse returns null for numbers too big to fit in an int, which are
  // certainly outside the board, so report them as an out-of-range column.
  final column = int.tryParse(text.substring(1)) ?? Board.size;

  return [row, column];
}

/// Prints the list of available commands.
void printHelp() {
  print('Comandes:');
  print('  B2            destapa la casella B2');
  print('  E1 flag       posa o treu una bandera (també "bandera")');
  print('  cheat         mostra o amaga les mines (també "trampes")');
  print('  help          mostra aquesta ajuda (també "ajuda")');
}
