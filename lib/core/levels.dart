import 'dart:math';

import 'board.dart';

/// How many hand-authored levels open the game before the generator takes over.
const int handcraftedCount = 4;

/// Published puzzle count. Tests require at least 150.
const int levelCount = 160;

/// Mistake budget. Generous at the start, tight on the last chapters.
int livesFor(int id) {
  if (id <= 10) return 6;
  if (id <= 30) return 5;
  if (id <= 70) return 4;
  if (id <= 120) return 3;
  return 2;
}

/// Arrow count grows by at most one from level to level.
int arrowsFor(int id) {
  if (id <= handcraftedCount) return id;
  final span = levelCount - (handcraftedCount + 1);
  final t = (id - (handcraftedCount + 1)) / span;
  return (handcraftedCount + 1) + (t * 21).floor();
}

/// Grid grows only when the arrow count steps into the next band.
int gridFor(int arrows) {
  if (arrows <= 6) return 4;
  if (arrows <= 11) return 5;
  if (arrows <= 16) return 6;
  if (arrows <= 22) return 7;
  return 8;
}

int chapterFor(int id) => ((id - 1) ~/ 16) + 1;

int _targetBlocks(int id) {
  if (id < 40) return 1;
  if (id < 100) return 2;
  return 3;
}

class Level {
  const Level({
    required this.id,
    required this.board,
    required this.solution,
    required this.lives,
    required this.chapter,
  });

  final int id;
  final Board board;

  /// Arrow ids in an order that clears the board. Each one has a free path
  /// at the moment it is removed.
  final List<int> solution;
  final int lives;
  final int chapter;
}

class LevelCatalog {
  LevelCatalog._();

  static List<Level>? _all;

  static List<Level> get all => _all ??= buildLevels();

  static Level byId(int id) {
    final levels = all;
    if (id < 1 || id > levels.length) {
      throw RangeError('level $id');
    }
    return levels[id - 1];
  }
}

List<Level> buildLevels() {
  final levels = <Level>[
    _hand(
      1,
      [const Arrow(id: 0, row: 1, col: 1, direction: Direction.right)],
      [0],
    ),
    _hand(
      2,
      const [
        Arrow(id: 0, row: 1, col: 1, direction: Direction.right),
        Arrow(id: 1, row: 1, col: 2, direction: Direction.up),
      ],
      [1, 0],
    ),
    _hand(
      3,
      const [
        Arrow(id: 0, row: 1, col: 1, direction: Direction.right),
        Arrow(id: 1, row: 1, col: 3, direction: Direction.down),
        Arrow(id: 2, row: 3, col: 3, direction: Direction.left),
      ],
      [2, 1, 0],
    ),
    _hand(
      4,
      const [
        Arrow(id: 0, row: 0, col: 1, direction: Direction.down),
        Arrow(id: 1, row: 2, col: 1, direction: Direction.right),
        Arrow(id: 2, row: 2, col: 3, direction: Direction.up),
        Arrow(id: 3, row: 3, col: 0, direction: Direction.right),
      ],
      [3, 2, 1, 0],
    ),
  ];
  for (var id = handcraftedCount + 1; id <= levelCount; id++) {
    levels.add(_generated(id));
  }
  return levels;
}

Level _hand(int id, List<Arrow> arrows, List<int> solution) {
  final grid = gridFor(arrowsFor(id));
  return Level(
    id: id,
    board: Board(rows: grid, cols: grid, arrows: arrows),
    solution: solution,
    lives: livesFor(id),
    chapter: chapterFor(id),
  );
}

Level _generated(int id) {
  final arrows = arrowsFor(id);
  final grid = gridFor(arrows);
  final seed = 0xA11010 + id * 104729;
  for (var attempt = 0; attempt < 40; attempt++) {
    final built = _tryGenerate(
      seed: seed + attempt * 9973,
      rows: grid,
      cols: grid,
      target: arrows,
      targetBlocks: _targetBlocks(id),
    );
    if (built != null) {
      return Level(
        id: id,
        board: built.$1,
        solution: built.$2,
        lives: livesFor(id),
        chapter: chapterFor(id),
      );
    }
  }
  throw StateError('could not build a solvable level $id ($grid×$grid, $arrows arrows)');
}

/// Places arrows in reverse-solution order. A new arrow is only dropped on a
/// cell whose own exit is currently clear, so removing arrows from last to
/// first is always a solution: later arrows are the only things that can
/// block earlier ones, and they are gone by the time the earlier arrow moves.
(Board, List<int>)? _tryGenerate({
  required int seed,
  required int rows,
  required int cols,
  required int target,
  required int targetBlocks,
}) {
  final rng = Random(seed);
  final placed = <Arrow>[];
  final occupied = <(int, int)>{};
  final dirCounts = {for (final d in Direction.values) d: 0};

  bool clear(int r, int c, Direction d) {
    final (dr, dc) = d.delta;
    var rr = r + dr;
    var cc = c + dc;
    while (rr >= 0 && cc >= 0 && rr < rows && cc < cols) {
      if (occupied.contains((rr, cc))) return false;
      rr += dr;
      cc += dc;
    }
    return true;
  }

  bool onPath(Arrow arrow, int row, int col) {
    final (dr, dc) = arrow.direction.delta;
    var r = arrow.row + dr;
    var c = arrow.col + dc;
    while (r >= 0 && c >= 0 && r < rows && c < cols) {
      if (r == row && c == col) return true;
      r += dr;
      c += dc;
    }
    return false;
  }

  for (var i = 0; i < target; i++) {
    final options = <({int r, int c, Direction d, int blocks, double spread})>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (occupied.contains((r, c))) continue;
        var nearest = 99;
        for (final a in placed) {
          final dist = (a.row - r).abs() + (a.col - c).abs();
          if (dist < nearest) nearest = dist;
        }
        var blocks = 0;
        for (final a in placed) {
          if (onPath(a, r, c)) blocks++;
        }
        for (final d in Direction.values) {
          if (!clear(r, c, d)) continue;
          options.add((r: r, c: c, d: d, blocks: blocks, spread: nearest.toDouble()));
        }
      }
    }
    if (options.isEmpty) return null;

    var total = 0.0;
    final weights = List<double>.filled(options.length, 0);
    for (var n = 0; n < options.length; n++) {
      final o = options[n];
      final diff = (o.blocks - targetBlocks).abs();
      final blockScore = switch (diff) {
        0 => 4.0,
        1 => 1.6,
        _ => 0.45,
      };
      final dirScore = 1.0 / (1 + dirCounts[o.d]!);
      // Early boards breathe; later boards may sit tighter.
      final air = targetBlocks <= 1 ? (0.75 + 0.2 * min(o.spread, 4)) : 1.0;
      final w = blockScore * (0.65 + 0.35 * dirScore) * air;
      weights[n] = w;
      total += w;
    }
    var roll = rng.nextDouble() * total;
    var pick = options.length - 1;
    for (var n = 0; n < options.length; n++) {
      roll -= weights[n];
      if (roll <= 0) {
        pick = n;
        break;
      }
    }
    final chosen = options[pick];
    placed.add(Arrow(id: placed.length, row: chosen.r, col: chosen.c, direction: chosen.d));
    occupied.add((chosen.r, chosen.c));
    dirCounts[chosen.d] = dirCounts[chosen.d]! + 1;
  }

  final board = Board(rows: rows, cols: cols, arrows: placed);
  final solution = [for (var i = placed.length - 1; i >= 0; i--) i];
  if (!_solves(board, solution)) return null;
  return (board, solution);
}

bool _solves(Board board, List<int> solution) {
  var current = board;
  final seen = <int>{};
  for (final id in solution) {
    if (!seen.add(id)) return false;
    final arrow = current.byId(id);
    if (arrow == null || !current.pathClear(arrow)) return false;
    current = current.without(id);
  }
  return current.isClear && seen.length == board.arrows.length;
}
