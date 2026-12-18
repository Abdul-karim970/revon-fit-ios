import 'dart:math';

import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/theme.dart';
import 'common.dart';

typedef ChartPoint = ({DateTime date, double? value});

/// One measurement over time. Tap or drag to read a single day.
class TimeChart extends StatefulWidget {
  const TimeChart({super.key, required this.points, required this.unit, this.line = false, this.target});

  final List<ChartPoint> points;
  final String Function(double) unit;

  /// A line for values between readings (weight), bars for daily totals.
  final bool line;
  final double? target;

  @override
  State<TimeChart> createState() => _TimeChartState();
}

class _TimeChartState extends State<TimeChart> {
  int? _picked;

  void _pick(double x, double width) {
    final n = widget.points.length;
    if (n == 0 || width <= _Painter.left) return;
    final at = widget.line && n > 1
        ? ((x - _Painter.left) / (width - _Painter.left) * (n - 1)).round()
        : ((x - _Painter.left) / (width - _Painter.left) * n).floor();
    setState(() => _picked = at.clamp(0, n - 1));
  }

  @override
  void didUpdateWidget(TimeChart old) {
    super.didUpdateWidget(old);
    if (old.points.length != widget.points.length) _picked = null;
  }

  String _read(BuildContext context, ChartPoint p) =>
      '${context.shortDay(p.date)}: ${p.value?.isFinite != true ? context.t.noData : widget.unit(p.value!)}';

  @override
  Widget build(BuildContext context) {
    final points = widget.points;
    if (points.isEmpty) return Text(context.t.noData, style: muted(context));
    final picked = _picked == null || _picked! >= points.length ? null : points[_picked!];
    final latest = points.lastWhere((p) => p.value?.isFinite == true, orElse: () => points.last);
    return Semantics(
      label: _read(context, latest),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_read(context, picked ?? latest), style: context.text.bodySmall!.copyWith(color: Palette.silver)),
          gap8,
          LayoutBuilder(
            builder: (context, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _pick(d.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (d) => _pick(d.localPosition.dx, box.maxWidth),
              child: CustomPaint(
                size: Size(box.maxWidth, 160),
                painter: _Painter(
                  points: points,
                  line: widget.line,
                  target: widget.target,
                  picked: _picked,
                  first: context.shortDay(points.first.date),
                  last: context.shortDay(points.last.date),
                  number: NumberFormat.compact(locale: Localizations.localeOf(context).languageCode),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Painter extends CustomPainter {
  _Painter({
    required this.points,
    required this.line,
    required this.target,
    required this.picked,
    required this.first,
    required this.last,
    required this.number,
  });

  static const left = 40.0;
  static const _bottom = 22.0;

  final List<ChartPoint> points;
  final bool line;
  final double? target;
  final int? picked;
  final String first;
  final String last;
  final NumberFormat number;

  void _label(Canvas canvas, String text, Offset at, {bool right = false, bool end = false}) {
    final p = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontFamily: 'Barlow', fontSize: 12, color: Palette.muted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, Offset(right || end ? at.dx - p.width : at.dx, at.dy));
  }

  /// A round step so that about four lines cover the range.
  static double _step(double range) {
    final raw = max(range, 1e-6) / 3;
    final base = pow(10, (log(raw) / ln10).floor()).toDouble();
    return [1, 2, 2.5, 5, 10].map((m) => m * base).firstWhere((s) => s >= raw);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.width <= left) return;
    final values = [for (final p in points) if (p.value?.isFinite == true) p.value!, if (target?.isFinite == true) target!];
    var top = values.isEmpty ? 1.0 : values.reduce(max);
    var low = line && values.isNotEmpty ? values.reduce(min) : 0.0;
    if (line) {
      top += 1;
      low = max(0, low - 1);
    }
    if (top <= low) top = low + 1;
    // Workouts and steps are counted, so there is no line at half a workout.
    final step = line ? _step(top - low) : max(1.0, _step(top - low));
    low = (low / step).floor() * step;
    top = (top / step).ceil() * step;

    final plot = Rect.fromLTRB(left, 6, size.width, size.height - _bottom);
    double y(double v) => plot.bottom - (v - low) / (top - low) * plot.height;
    final grid = Paint()
      ..color = Palette.line
      ..strokeWidth = 1;
    for (var v = low; v <= top + step / 2; v += step) {
      canvas.drawLine(Offset(left, y(v)), Offset(size.width, y(v)), grid);
      _label(canvas, number.format(v), Offset(left - 8, y(v) - 8), right: true);
    }
    _label(canvas, first, Offset(left, plot.bottom + 5));
    if (points.length > 1) _label(canvas, last, Offset(size.width, plot.bottom + 5), end: true);

    if (target case final goal? when goal.isFinite) {
      final dash = Paint()
        ..color = Palette.silver
        ..strokeWidth = 1.5;
      for (var x = left; x < size.width; x += 9) {
        canvas.drawLine(Offset(x, y(goal)), Offset(min(x + 5, size.width), y(goal)), dash);
      }
    }

    final gold = Paint()..color = Palette.gold;
    if (line) {
      double x(int i) => points.length == 1 ? plot.center.dx : left + 5 + (plot.width - 10) * i / (points.length - 1);
      final path = Path();
      var started = false;
      for (final (i, p) in points.indexed) {
        if (p.value == null || !p.value!.isFinite) continue;
        started ? path.lineTo(x(i), y(p.value!)) : path.moveTo(x(i), y(p.value!));
        started = true;
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Palette.gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
      for (final (i, p) in points.indexed) {
        if (p.value == null || !p.value!.isFinite || (points.length > 14 && i != picked && i != points.length - 1)) continue;
        canvas.drawCircle(Offset(x(i), y(p.value!)), i == picked ? 6 : 4, i == picked ? (Paint()..color = Colors.white) : gold);
      }
      return;
    }
    final slot = plot.width / points.length;
    final width = max(2.0, min(slot - 2, 18.0));
    for (final (i, p) in points.indexed) {
      if (p.value == null || !p.value!.isFinite || p.value == 0) continue;
      final x = left + slot * i + (slot - width) / 2;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(x, y(p.value!), x + width, plot.bottom),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        i == picked ? (Paint()..color = Colors.white) : gold,
      );
    }
  }

  @override
  bool shouldRepaint(_Painter old) => old.points != points || old.picked != picked || old.target != target || old.first != first;
}
