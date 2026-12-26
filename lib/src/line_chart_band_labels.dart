import 'package:material_ui/material_ui.dart';

import 'line_chart_data.dart';
import 'projection.dart';
import 'style.dart';
import 'text_painter.dart';

/// Paints [HorizontalBand.insetLabel] values inside the chart's plot area
/// near the right edge, at reduced opacity, with a subtle background chip so
/// the label remains readable when the data line crosses over it.
class LineChartBandLabels extends StatelessWidget {
  final LineChartStyle style;
  final LineChartData data;

  const LineChartBandLabels({Key? key, required this.style, required this.data})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bands = style.backgroundBands;
    if (bands == null || bands.isEmpty) {
      return const SizedBox.shrink();
    }
    final hasAnyLabel = bands.any((b) => (b.insetLabel ?? '').isNotEmpty);
    if (!hasAnyLabel) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return IgnorePointer(
          child: CustomPaint(
            size: size,
            painter: _BandLabelsPainter(style: style, data: data),
          ),
        );
      },
    );
  }
}

class _BandLabelsPainter extends CustomPainter {
  static const double _rightMargin = 8.0;
  static const double _horizontalPadding = 5.0;
  static const double _verticalPadding = 2.0;
  static const double _cornerRadius = 3.0;
  static const double _labelOpacity = 0.75;

  final LineChartStyle style;
  final LineChartData data;

  _BandLabelsPainter({required this.style, required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final bands = style.backgroundBands;
    if (bands == null || bands.isEmpty) return;
    final projection = Projection(style, size, data);

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final band in bands) {
      final label = band.insetLabel;
      if (label == null || label.isEmpty) continue;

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
      final bandRect = Rect.fromLTRB(
        0,
        top,
        size.width,
        bottom,
      ).intersect(Offset.zero & size);
      if (bandRect.isEmpty) continue;

      final resolvedStyle = band.textStyle ?? _fallbackTextStyleWithOpacity();
      if (resolvedStyle == null) continue;

      final painter = createTextPainter(resolvedStyle, label);
      final chipRight = size.width - _rightMargin;
      final chipLeft = band.showLabelChip
          ? chipRight - painter.width - (2 * _horizontalPadding)
          : chipRight - painter.width;
      if (chipLeft < 0) continue;
      final centerY = bandRect.center.dy;
      final chipTop = centerY - (painter.height / 2) - _verticalPadding;
      final chipBottom = chipTop + painter.height + (2 * _verticalPadding);
      final textLeft = band.showLabelChip
          ? chipLeft + _horizontalPadding
          : chipLeft;
      final textTop = chipTop + _verticalPadding;

      if (band.showLabelChip) {
        // Lerp toward white keeps the chip recognizably tied to the band
        // without reading as a solid label plate.
        final chipRect = Rect.fromLTRB(
          chipLeft,
          chipTop,
          chipRight,
          chipBottom,
        ).intersect(Offset.zero & size);
        final chipPaint = Paint()
          ..color = Color.lerp(
            band.color,
            const Color(0xFFFFFFFF),
            0.7,
          )!.withValues(alpha: 0.6)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(
          RRect.fromRectAndRadius(chipRect, Radius.circular(_cornerRadius)),
          chipPaint,
        );
      }

      painter.paint(canvas, Offset(textLeft, textTop));
    }
    canvas.restore();
  }

  TextStyle? _fallbackTextStyleWithOpacity() {
    final base = _textStyle();
    if (base == null) return null;
    return base.copyWith(color: base.color?.withValues(alpha: _labelOpacity));
  }

  TextStyle? _textStyle() {
    return style.leftAxisStyle?.textStyle ??
        style.rightAxisStyle?.textStyle ??
        style.topAxisStyle?.textStyle ??
        style.bottomAxisStyle?.textStyle;
  }

  @override
  bool shouldRepaint(covariant _BandLabelsPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.data != data;
}
