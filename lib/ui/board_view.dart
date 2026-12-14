import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/board.dart';
import '../l10n/strings.dart';
import 'theme.dart';

class BoardView extends StatefulWidget {
  const BoardView({
    super.key,
    required this.board,
    required this.onTap,
    this.leavingId,
    this.shakeId,
    this.shakeNonce = 0,
    this.highlightId,
    this.onLeaveDone,
    this.interactive = true,
  });

  final Board board;
  final ValueChanged<int> onTap;
  final int? leavingId;
  final int? shakeId;
  final int shakeNonce;
  final int? highlightId;
  final VoidCallback? onLeaveDone;
  final bool interactive;

  @override
  State<BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<BoardView> with TickerProviderStateMixin {
  late final AnimationController _leave;
  late final Animation<double> _leaveCurve;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _leave = AnimationController(vsync: this, duration: const Duration(milliseconds: 340))
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) widget.onLeaveDone?.call();
      });
    _leaveCurve = CurvedAnimation(parent: _leave, curve: Curves.easeInCubic);
    _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(BoardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leavingId != null && widget.leavingId != oldWidget.leavingId) {
      final arrow = widget.board.byId(widget.leavingId!);
      final steps = arrow == null ? 1 : widget.board.stepsToExit(arrow);
      _leave.duration = Duration(milliseconds: (160 + steps * 75).clamp(260, 640).round());
      _leave.forward(from: 0);
    }
    if (widget.shakeNonce != oldWidget.shakeNonce) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _leave.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final strings = S.of(context);
    return AspectRatio(
      aspectRatio: widget.board.cols / widget.board.rows,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / widget.board.cols;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: colors.board,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: colors.boardLine),
              boxShadow: [BoxShadow(color: const Color(0x14000000), blurRadius: 28, offset: const Offset(0, 14))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Stack(
                  children: [
                    for (var r = 0; r < widget.board.rows; r++)
                      for (var c = 0; c < widget.board.cols; c++)
                        if (widget.board.at(r, c) == null)
                          Positioned(
                            left: c * cell,
                            top: r * cell,
                            width: cell,
                            height: cell,
                            child: Center(
                              child: Container(
                                width: 4,
                                height: 4,
                                decoration: BoxDecoration(color: colors.ink.withValues(alpha: 0.08), shape: BoxShape.circle),
                              ),
                            ),
                          ),
                    for (final arrow in widget.board.arrows)
                      _placed(
                        arrow: arrow,
                        cell: cell,
                        colors: colors,
                        strings: strings,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _placed({required Arrow arrow, required double cell, required GameColors colors, required S strings}) {
    var dx = 0.0;
    var dy = 0.0;
    var opacity = 1.0;
    if (widget.leavingId == arrow.id) {
      final (dr, dc) = arrow.direction.delta;
      final distance = cell * widget.board.stepsToExit(arrow) * _leaveCurve.value;
      dx = dc * distance;
      dy = dr * distance;
      opacity = 1 - _leaveCurve.value * 0.35;
    } else if (widget.shakeId == arrow.id && _shake.value > 0 && _shake.value < 1) {
      final t = _shake.value;
      dx = sin(t * pi * 5) * (1 - t) * 7;
    }
    final highlight = widget.highlightId == arrow.id;
    final direction = strings.directionName(arrow.direction.key);
    return Positioned(
      left: arrow.col * cell + dx,
      top: arrow.row * cell + dy,
      width: cell,
      height: cell,
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Semantics(
          button: widget.interactive,
          label: strings.arrowSemantics(direction, arrow.row + 1, arrow.col + 1),
          child: GestureDetector(
            key: Key('arrow-${arrow.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: widget.interactive ? () => widget.onTap(arrow.id) : null,
            child: CustomPaint(
              painter: _ArrowPainter(
                direction: arrow.direction,
                color: colors.arrow(arrow.direction.name),
                highlight: highlight,
                highlightColor: colors.accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter({required this.direction, required this.color, required this.highlight, required this.highlightColor});

  final Direction direction;
  final Color color;
  final bool highlight;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.rotate(switch (direction) {
      Direction.up => 0,
      Direction.right => pi / 2,
      Direction.down => pi,
      Direction.left => -pi / 2,
    });
    if (highlight) {
      canvas.drawCircle(
        Offset.zero,
        w * 0.42,
        Paint()..color = highlightColor.withValues(alpha: 0.16),
      );
    }
    final shaftW = w * 0.20;
    final headW = w * 0.46;
    final headH = h * 0.26;
    final total = h * 0.62;
    final top = -total / 2;
    final neck = top + headH;
    final bottom = total / 2;
    final head = Path()
      ..moveTo(0, top)
      ..lineTo(headW / 2, neck)
      ..lineTo(-headW / 2, neck)
      ..close();
    final shaft = RRect.fromRectAndRadius(
      Rect.fromLTRB(-shaftW / 2, neck - shaftW * 0.15, shaftW / 2, bottom),
      Radius.circular(shaftW / 2),
    );
    final shadow = Paint()..color = const Color(0x33000000);
    canvas.drawPath(head.shift(const Offset(0, 1.6)), shadow);
    canvas.drawRRect(shaft.shift(const Offset(0, 1.6)), shadow);
    final fill = Paint()..color = color;
    canvas.drawPath(head, fill);
    canvas.drawRRect(shaft, fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.direction != direction || oldDelegate.color != color || oldDelegate.highlight != highlight;
}
