import 'dart:io';

import 'package:buscaminas/board.dart';

const helpWords = {'help', 'ajuda'};
const cheatWords = {'cheat', 'trampes'};
const flagWords = {'flag', 'bandera'};

void main() {
  final board = Board(rows: 6, columns: 10);

  while (true) {
    print(board);
    stdout.write('Escriu una comanda: ');

    final input = stdin.readLineSync();
    if (input == null) break;

    final trimmed = input.trim().toLowerCase();
    if (trimmed.isEmpty) continue;

    final parts = trimmed.split(' ');
    final first = parts.first;

    if (helpWords.contains(first)) {
      printHelp();
      continue;
    }

    if (cheatWords.contains(first)) {
      board.toggleCheat();
      continue;
    }

    final coords = parseCoordinates(first);
    if (coords == null) {
      print('Comanda no vàlida. Escriu "help".');
      continue;
    }

    final row = coords[0];
    final column = coords[1];

    if (row < 0 || row >= board.rows || column < 0 || column >= board.columns) {
      print('Fora del tauler.');
      continue;
    }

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

List<int>? parseCoordinates(String token) {
  final text = token.trim().toUpperCase();
  if (text.length < 2 || text.length > 3) return null;

  final row = text.codeUnitAt(0) - 'A'.codeUnitAt(0);
  final column = int.tryParse(text.substring(1));

  if (row < 0 || column == null) return null;

  return [row, column];
}

void printHelp() {
  print('Comandes:');
  print('  B2            destapa la casella B2');
  print('  E1 flag       posa o treu una bandera (també "bandera")');
  print('  cheat         mostra o amaga les mines (també "trampes")');
  print('  help          mostra aquesta ajuda (també "ajuda")');
}
