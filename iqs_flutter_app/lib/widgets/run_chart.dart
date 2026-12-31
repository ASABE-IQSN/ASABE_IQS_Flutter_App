import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

class ChartLine {
  const ChartLine(this.name, this.unit, this.values, {this.digits = 0});
  final String name, unit;
  final List<double> values;
  final int digits;
}

/// One small chart for each measure, sharing the distance or time below them.
/// Touch and drag to read the values at one point.
class RunChart extends StatefulWidget {
  const RunChart({super.key, required this.x, required this.xUnit, required this.lines, this.minX = 1, this.panelHeight = 110});

  final List<double> x;
  final String xUnit;
  final List<ChartLine> lines;

  /// The axis is at least this long, so a run that just started isn't stretched out.
  final double minX;
  final double panelHeight;

  @override
  State<RunChart> createState() => _RunChartState();
}

class _RunChartState extends State<RunChart> {
  int? _at;

  void _touch(Offset spot, double width) {
    if (widget.x.isEmpty) return;
    final target = spot.dx / width * max(widget.x.last, widget.minX);
    var low = 0, high = widget.x.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      widget.x[mid] < target ? low = mid + 1 : high = mid;
    }
    setState(() => _at = low);
  }

  void _release([_]) => setState(() => _at = null);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final at = _at != null && _at! < widget.x.length ? _at : null;
    final endX = max(widget.x.lastOrNull ?? 0, widget.minX);
    return LayoutBuilder(builder: (context, box) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _touch(d.localPosition, box.maxWidth),
        onTapUp: _release,
        onHorizontalDragStart: (d) => _touch(d.localPosition, box.maxWidth),
        onHorizontalDragUpdate: (d) => _touch(d.localPosition, box.maxWidth),
        onHorizontalDragEnd: _release,
        onHorizontalDragCancel: _release,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final line in widget.lines) ...[
            Builder(builder: (context) {
              final top = _roundUp(line.values.fold(0.0, max));
              String show(double v) => '${v.toStringAsFixed(line.digits)} ${line.unit}';
              return Column(children: [
                Row(children: [
                  Expanded(child: Text(line.name, style: context.text.titleSmall)),
                  Text(
                    line.values.isEmpty ? '' : at == null ? 'Peak ${show(line.values.reduce(max))}' : show(line.values[at]),
                    style: context.text.titleSmall?.copyWith(
                        color: at == null ? c.muted : c.text, fontFeatures: steadyDigits),
                  ),
                ]),
                const SizedBox(height: 4),
                RepaintBoundary(
                  child: CustomPaint(
                    size: Size(box.maxWidth, widget.panelHeight),
                    painter: _LinePainter(
                      x: widget.x,
                      y: line.values,
                      count: line.values.length,
                      endX: endX,
                      top: top,
                      at: at,
                      colors: c,
                      labels: context.text.labelMedium!.copyWith(color: c.muted),
                    ),
                  ),
                ),
              ]);
            }),
            const SizedBox(height: 12),
          ],
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('0', style: context.text.bodySmall),
            if (at != null)
              Text('${widget.x[at].toStringAsFixed(1)} ${widget.xUnit}',
                  style: context.text.titleSmall?.copyWith(fontFeatures: steadyDigits)),
            Text('${endX.round()} ${widget.xUnit}', style: context.text.bodySmall),
          ]),
        ]),
      );
    });
  }
}

/// A round number at or just above [value], for the top of the axis.
double _roundUp(double value) {
  if (value <= 0) return 1;
  final size = pow(10, (log(value) / ln10).floor()).toDouble();
  for (final step in const [1, 1.5, 2, 3, 4, 5, 6, 8, 10]) {
    if (step * size >= value) return step * size;
  }
  return value;
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.x,
    required this.y,
    required this.count,
    required this.endX,
    required this.top,
    required this.at,
    required this.colors,
    required this.labels,
  });

  final List<double> x, y;

  /// Kept apart from [y], because a live chart adds to the same list.
  final int count;
  final double endX, top;
  final int? at;
  final IqsColors colors;
  final TextStyle labels;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()..color = colors.line;
    for (final part in const [0.0, .5, 1.0]) {
      canvas.drawLine(Offset(0, size.height * part), Offset(size.width, size.height * part), grid);
    }
    if (count > 0) {
      Offset point(int i) => Offset(x[i] / endX * size.width, size.height * (1 - y[i] / top));
      final line = Path()..moveTo(point(0).dx, point(0).dy);
      // More points than pixels can't be seen, only paid for.
      final step = max(1, count ~/ size.width);
      for (var i = step; i < count; i += step) {
        line.lineTo(point(i).dx, point(i).dy);
      }
      line.lineTo(point(count - 1).dx, point(count - 1).dy);
      final area = Path.from(line)
        ..lineTo(point(count - 1).dx, size.height)
        ..lineTo(point(0).dx, size.height)
        ..close();
      canvas
        ..drawPath(area, Paint()..color = colors.accent.withValues(alpha: .10))
        ..drawPath(
            line,
            Paint()
              ..color = colors.accent
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..strokeJoin = StrokeJoin.round);
      if (at != null && at! < count) {
        final spot = point(at!);
        canvas
          ..drawLine(Offset(spot.dx, 0), Offset(spot.dx, size.height), Paint()..color = colors.muted)
          ..drawCircle(spot, 7, Paint()..color = colors.card)
          ..drawCircle(spot, 5, Paint()..color = colors.accent);
      }
    }
    final text = TextPainter(
      text: TextSpan(text: top >= 10 ? top.round().toString() : top.toString(), style: labels),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, const Offset(2, 2));
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.count != count || old.at != at || old.endX != endX || old.top != top || old.x != x || old.colors != colors;
}
