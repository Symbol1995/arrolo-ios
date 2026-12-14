import 'dart:math';

/// The four ways an arrow can leave the board.
enum Direction { up, right, down, left }

extension DirectionX on Direction {
  (int dr, int dc) get delta => switch (this) {
    Direction.up => (-1, 0),
    Direction.right => (0, 1),
    Direction.down => (1, 0),
    Direction.left => (0, -1),
  };

  String get key => switch (this) {
    Direction.up => 'dirUp',
    Direction.right => 'dirRight',
    Direction.down => 'dirDown',
    Direction.left => 'dirLeft',
  };
}

class Arrow {
  const Arrow({required this.id, required this.row, required this.col, required this.direction});

  final int id;
  final int row;
  final int col;
  final Direction direction;
}

/// Immutable arrow board. An arrow may leave only when every cell from it to the
/// edge, in the direction it points, is empty.
class Board {
  Board({required this.rows, required this.cols, required List<Arrow> arrows})
    : arrows = List.unmodifiable(arrows),
      _byId = {for (final a in arrows) a.id: a},
      _cells = {for (final a in arrows) (a.row, a.col): a} {
    if (_byId.length != arrows.length) {
      throw ArgumentError('duplicate arrow id');
    }
    if (_cells.length != arrows.length) {
      throw ArgumentError('two arrows share a cell');
    }
    for (final a in arrows) {
      if (a.row < 0 || a.col < 0 || a.row >= rows || a.col >= cols) {
        throw ArgumentError('arrow ${a.id} is outside the board');
      }
    }
  }

  final int rows;
  final int cols;
  final List<Arrow> arrows;
  final Map<int, Arrow> _byId;
  final Map<(int, int), Arrow> _cells;

  bool get isClear => arrows.isEmpty;

  Arrow? byId(int id) => _byId[id];

  Arrow? at(int row, int col) => _cells[(row, col)];

  bool pathClear(Arrow arrow) {
    final (dr, dc) = arrow.direction.delta;
    var r = arrow.row + dr;
    var c = arrow.col + dc;
    while (r >= 0 && c >= 0 && r < rows && c < cols) {
      if (_cells.containsKey((r, c))) return false;
      r += dr;
      c += dc;
    }
    return true;
  }

  /// How many cell-steps the glyph travels before it is fully off the board.
  int stepsToExit(Arrow arrow) {
    final (dr, dc) = arrow.direction.delta;
    var r = arrow.row;
    var c = arrow.col;
    var steps = 0;
    while (r >= 0 && c >= 0 && r < rows && c < cols) {
      r += dr;
      c += dc;
      steps++;
    }
    return max(1, steps);
  }

  List<Arrow> get free => [for (final a in arrows) if (pathClear(a)) a];

  Board without(int id) => Board(
    rows: rows,
    cols: cols,
    arrows: [for (final a in arrows) if (a.id != id) a],
  );

  String toAscii() {
    const glyph = {
      Direction.up: '↑',
      Direction.right: '→',
      Direction.down: '↓',
      Direction.left: '←',
    };
    final grid = List.generate(rows, (_) => List.filled(cols, '·'));
    for (final a in arrows) {
      grid[a.row][a.col] = glyph[a.direction]!;
    }
    return grid.map((row) => row.join(' ')).join('\n');
  }
}
