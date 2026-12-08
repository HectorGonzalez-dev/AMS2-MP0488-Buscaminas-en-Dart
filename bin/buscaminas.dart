import 'dart:io';

import 'package:buscaminas/board.dart';

// Accepted aliases for the special commands (Catalan and English).
const helpWords = {'help', 'ajuda'};
const cheatWords = {'cheat', 'trampes'};
const flagWords = {'flag', 'bandera'};

void main() {
  // The game starts with a fixed 6x10 board.
  final board = Board(rows: 6, columns: 10);

  // Main game loop: show the board, read a command, apply it, repeat.
  while (true) {
    print(board);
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

    // "help" / "ajuda": print the command list.
    if (helpWords.contains(first)) {
      printHelp();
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
    if (row < 0 || row >= board.rows || column < 0 || column >= board.columns) {
      print('Fora del tauler.');
      continue;
    }

    // A second word, if present, may ask to flag the tile instead of revealing it.
    final wantsFlag = parts.length == 2 && flagWords.contains(parts[1]);

    if (parts.length == 1) {
      board.reveal(row, column);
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
  // A coordinate is one letter followed by one or two digits (e.g. "B2", "J10").
  if (!RegExp(r'^[A-Z][0-9]{1,2}$').hasMatch(text)) return null;

  // 'A' becomes row 0, 'B' row 1, and so on.
  final row = text.codeUnitAt(0) - 'A'.codeUnitAt(0);
  final column = int.parse(text.substring(1));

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
