import 'tile.dart';

class Board {
  int rows;
  int columns;
  List<List<Tile>> tiles;

  Board({this.rows = 10, this.columns = 10})
    : tiles = List.generate(rows, (_) => List.generate(columns, (_) => Tile()));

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

  @override
  String toString() {
    String result = '';

    for (int i = 0; i < rows; i++) {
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
