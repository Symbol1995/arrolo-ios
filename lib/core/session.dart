import 'board.dart';
import 'levels.dart';

enum TapKind { clear, blocked, failed, ignored }

class TapResult {
  const TapResult(this.kind, {this.id});

  final TapKind kind;
  final int? id;
}

class _Snap {
  const _Snap(this.board, this.lives);
  final Board board;
  final int lives;
}

/// One attempt at a level. Blocked taps spend a life. Undo puts the life back.
class Session {
  Session(this.level) : board = level.board, lives = level.lives;

  final Level level;
  Board board;
  final List<_Snap> _undo = [];
  int lives;

  int get startLives => level.lives;
  int get mistakes => startLives - lives;
  bool get canUndo => _undo.isNotEmpty;
  bool get won => board.isClear;
  bool get failed => lives <= 0 && !won;

  /// 3 if the board is clear with no mistakes left standing, 2 if only a
  /// third of the budget was spent, otherwise 1. Undo refunds the mistake.
  int get stars {
    if (!won) return 0;
    if (mistakes <= 0) return 3;
    if (mistakes <= (startLives / 3).ceil()) return 2;
    return 1;
  }

  TapResult tap(int id) {
    if (won || failed) return const TapResult(TapKind.ignored);
    final arrow = board.byId(id);
    if (arrow == null) return const TapResult(TapKind.ignored);
    if (!board.pathClear(arrow)) {
      _undo.add(_Snap(board, lives));
      lives -= 1;
      if (lives <= 0) return TapResult(TapKind.failed, id: id);
      return TapResult(TapKind.blocked, id: id);
    }
    return TapResult(TapKind.clear, id: id);
  }

  void commitRemove(int id) {
    if (board.byId(id) == null) return;
    _undo.add(_Snap(board, lives));
    board = board.without(id);
  }

  void undo() {
    if (_undo.isEmpty) return;
    final snap = _undo.removeLast();
    board = snap.board;
    lives = snap.lives;
  }

  void restart() {
    board = level.board;
    lives = startLives;
    _undo.clear();
  }

  /// An arrow that can leave right now. Prefers the authored solution so a
  /// hint teaches the intended order when the player is still on it.
  int? hint() {
    for (final id in level.solution) {
      final arrow = board.byId(id);
      if (arrow != null && board.pathClear(arrow)) return id;
    }
    final open = board.free;
    if (open.isEmpty) return null;
    return open.first.id;
  }
}
