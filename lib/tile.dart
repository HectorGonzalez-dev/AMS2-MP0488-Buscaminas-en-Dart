
class Tile {
  bool hasMine;
  bool isRevealed;
  bool isFlagged;
  int adjacentMines;

  Tile({
    this.hasMine = false,
    this.isRevealed = false,
    this.isFlagged = false,
    this.adjacentMines = 0,
  });
}
