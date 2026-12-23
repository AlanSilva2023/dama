class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  bool get isOnBoard => row >= 0 && row < 8 && col >= 0 && col < 8;
  bool get isDark => isOnBoard && (row + col) % 2 == 1;

  Position offset(int dr, int dc) => Position(row + dr, col + dc);

  @override
  bool operator ==(Object other) =>
      other is Position && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row,$col)';
}
