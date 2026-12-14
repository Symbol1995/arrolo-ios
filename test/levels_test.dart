import 'package:arrolo/core/levels.dart';
import 'package:arrolo/core/session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final levels = LevelCatalog.all;

  test('ships at least 150 solvable levels', () {
    expect(levels.length, greaterThanOrEqualTo(150));
    expect(levels.length, levelCount);
  });

  test('every level has a verified solution and a smooth curve', () {
    var previousArrows = 0;
    var previousGrid = 0;
    var previousLives = 99;
    for (final level in levels) {
      expect(level.id, levels.indexOf(level) + 1);
      expect(level.chapter, chapterFor(level.id));
      expect(level.board.arrows.length, arrowsFor(level.id), reason: 'level ${level.id}');
      expect(level.board.rows, gridFor(level.board.arrows.length));
      expect(level.board.cols, level.board.rows);
      expect(level.lives, livesFor(level.id));
      expect(level.board.arrows.length, greaterThanOrEqualTo(previousArrows), reason: 'arrow count dipped at ${level.id}');
      expect(level.board.rows, greaterThanOrEqualTo(previousGrid), reason: 'grid shrank at ${level.id}');
      expect(level.lives, lessThanOrEqualTo(previousLives), reason: 'lives increased at ${level.id}');
      previousArrows = level.board.arrows.length;
      previousGrid = level.board.rows;
      previousLives = level.lives;

      var board = level.board;
      final seen = <int>{};
      for (final id in level.solution) {
        expect(seen.add(id), isTrue, reason: 'duplicate id in level ${level.id}');
        final arrow = board.byId(id);
        expect(arrow, isNotNull, reason: 'level ${level.id} missing $id\n${board.toAscii()}');
        expect(board.pathClear(arrow!), isTrue, reason: 'level ${level.id} arrow $id blocked\n${board.toAscii()}');
        board = board.without(id);
      }
      expect(board.isClear, isTrue, reason: 'level ${level.id} not cleared\n${level.board.toAscii()}');
      expect(level.solution.length, level.board.arrows.length);
    }
    expect(levels.first.board.rows, lessThan(levels.last.board.rows));
    expect(levels.first.board.arrows.length, lessThan(levels.last.board.arrows.length));
    expect(levels.last.board.arrows.length, greaterThanOrEqualTo(20));
  });

  test('bucket averages rise across the campaign', () {
    final buckets = <double>[];
    for (var i = 0; i < levels.length; i += 20) {
      final slice = levels.skip(i).take(20);
      final avg = slice.map((level) => level.board.arrows.length).reduce((a, b) => a + b) / 20;
      buckets.add(avg);
    }
    for (var i = 1; i < buckets.length; i++) {
      expect(buckets[i], greaterThan(buckets[i - 1]));
    }
  });

  test('a blocked tap spends a life and undo refunds it', () {
    final session = Session(LevelCatalog.byId(2));
    expect(session.tap(0).kind, TapKind.blocked);
    expect(session.lives, livesFor(2) - 1);
    expect(session.board.byId(0), isNotNull);
    session.undo();
    expect(session.lives, livesFor(2));
    expect(session.canUndo, isFalse);
  });

  test('clearing with no mistakes is three stars', () {
    final session = Session(LevelCatalog.byId(1));
    expect(session.tap(0).kind, TapKind.clear);
    session.commitRemove(0);
    expect(session.won, isTrue);
    expect(session.stars, 3);
  });

  test('hints point at an arrow that can leave', () {
    for (final id in [1, 2, 3, 4, 20, 80, 150]) {
      final session = Session(LevelCatalog.byId(id));
      final hint = session.hint();
      expect(hint, isNotNull);
      expect(session.board.pathClear(session.board.byId(hint!)!), isTrue);
    }
  });

  test('spending the last life fails and undo recovers the board', () {
    final session = Session(LevelCatalog.byId(2));
    TapKind kind = TapKind.blocked;
    while (kind != TapKind.failed) {
      kind = session.tap(0).kind;
      if (kind == TapKind.failed) break;
      expect(kind, TapKind.blocked);
    }
    expect(session.failed, isTrue);
    expect(session.board.arrows, isNotEmpty);
    session.undo();
    expect(session.failed, isFalse);
    expect(session.lives, 1);
  });
}
