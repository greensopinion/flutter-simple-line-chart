import 'package:material_ui/material_ui.dart';

import 'line_chart_data.dart';
import 'projection.dart';
import 'style.dart';

/// Paints [LineChartStyle.backgroundBands] as filled horizontal rectangles
/// behind the chart's gridlines and datasets.
class LineChartBackgroundBands extends StatelessWidget {
  final LineChartStyle style;
  final LineChartData data;

  const LineChartBackgroundBands({
    Key? key,
    required this.style,
    required this.data,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bands = style.backgroundBands;
    if (bands == null || bands.isEmpty) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return CustomPaint(
          size: size,
          painter: _BackgroundBandsPainter(style: style, data: data),
        );
      },
    );
  }
}

class _BackgroundBandsPainter extends CustomPainter {
  final LineChartStyle style;
  final LineChartData data;

  _BackgroundBandsPainter({required this.style, required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final bands = style.backgroundBands;
    if (bands == null || bands.isEmpty) {
      return;
    }
    // Bands live in the same coordinate space as datasets on the left axis,
    // so we project through the same [Projection] the data series uses.
    final projection = Projection(style, size, data);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final band in bands) {
      final top = projection
          .toPixel(
            axisDependency: YAxisDependency.LEFT,
            data: Offset(0, band.yMax),
          )
          .dy;
      final bottom = projection
          .toPixel(
            axisDependency: YAxisDependency.LEFT,
            data: Offset(0, band.yMin),
          )
          .dy;
      final rect = Rect.fromLTRB(
        0,
        top,
        size.width,
        bottom,
      ).intersect(Offset.zero & size);
      if (rect.isEmpty) continue;
      final paint = Paint()
        ..color = band.color
        ..style = PaintingStyle.fill;
      canvas.drawRect(rect, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BackgroundBandsPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.data != data;
}
