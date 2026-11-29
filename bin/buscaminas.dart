import 'package:buscaminas/board.dart';
import 'dart:io';

void main() {
  final board = Board();

  // Muestra el tablero
  print(board);
  stdout.write("Escriu una comanda: ");

  // Recibe y parsea el input a coordenadas
  String? input = stdin.readLineSync();
  List<int>? coords = parseCoordinates(input);

  print(coords);

}

List<int>? parseCoordinates(String? input) {
  if (input == null || input.trim().isEmpty) {
    return null;
  }

  input = input.toUpperCase().trim();

  if (input.length < 2 || input.length > 3) return null;

  int row = input.codeUnitAt(0) - 'A'.codeUnitAt(0);
  int column = int.tryParse(input.substring(1)) ?? -1;

  if (row < 0 || column < 0) return null;

  return [row, column];
}