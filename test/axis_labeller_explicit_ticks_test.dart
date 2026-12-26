import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_line_chart/simple_line_chart.dart';
import 'package:simple_line_chart/src/axis_labeller.dart';

String _labelProvider(DataPoint point) => point.y.toStringAsFixed(0);

void main() {
  /// Builds a [LineChartStyle] with the given [leftAxisStyle] so that
  /// [AxisLabeller] can create a [Projection] from it.
  LineChartStyle _chartStyle(AxisStyle leftAxisStyle) {
    return LineChartStyle(
      legendStyle: null,
      datasetStyles: [DatasetStyle(color: Colors.blue)],
      leftAxisStyle: leftAxisStyle,
    );
  }

  /// Builds [LineChartData] spanning x: 0..10 and y: [minY]..[maxY].
  LineChartData _chartData({double minY = 0, double maxY = 300}) {
    return LineChartData(
      datasets: [
        Dataset(
          label: 'test',
          dataPoints: [
            DataPoint(x: 0, y: minY),
            DataPoint(x: 5, y: (minY + maxY) / 2),
            DataPoint(x: 10, y: maxY),
          ],
        ),
      ],
    );
  }

  AxisStyle _baseAxisStyle({List<double>? explicitTickValues}) {
    return AxisStyle(
      textStyle: const TextStyle(fontSize: 12),
      labelInsets: const EdgeInsets.only(right: 8),
      labelProvider: _labelProvider,
      lineColor: Colors.grey,
      absoluteMin: 0,
      absoluteMax: 300,
      explicitTickValues: explicitTickValues,
    );
  }

  group('AxisLabeller with explicitTickValues', () {
    test('places ticks at exactly the specified positions', () {
      final axisStyle = _baseAxisStyle(explicitTickValues: [83, 167, 250]);
      final data = _chartData(minY: 0, maxY: 300);
      final style = _chartStyle(axisStyle);

      final labeller = AxisLabeller(
        style,
        axisStyle,
        data,
        YAxisDependency.LEFT,
        AxisDimension.Y,
        400, // length in pixels
      );

      final labels = labeller.labelPoints();
      expect(labels.length, equals(3));
      expect(labels.map((l) => l.text).toList(), equals(['83', '167', '250']));
    });

    test('filters out values outside the axis range', () {
      final axisStyle = _baseAxisStyle(explicitTickValues: [83, 167, 250, 500]);
      final data = _chartData(minY: 0, maxY: 300);
      final style = _chartStyle(axisStyle);

      final labeller = AxisLabeller(
        style,
        axisStyle,
        data,
        YAxisDependency.LEFT,
        AxisDimension.Y,
        400,
      );

      final labels = labeller.labelPoints();
      // 500 is outside the axis max of 300, so it should be filtered out
      expect(labels.length, equals(3));
      expect(labels.map((l) => l.text).toList(), equals(['83', '167', '250']));
    });

    test('without explicitTickValues produces labels via interval logic', () {
      final axisStyle = _baseAxisStyle(explicitTickValues: null);
      final data = _chartData(minY: 0, maxY: 300);
      final style = _chartStyle(axisStyle);

      final labeller = AxisLabeller(
        style,
        axisStyle,
        data,
        YAxisDependency.LEFT,
        AxisDimension.Y,
        400,
      );

      final labels = labeller.labelPoints();
      // With null explicitTickValues, the interval logic produces labels.
      expect(labels.isNotEmpty, isTrue);
      // None of the labels should exactly match the EU tick pattern
      final labelTexts = labels.map((l) => l.text).toSet();
      expect(labelTexts, isNot(equals({'83', '167', '250'})));
    });
  });

  group('AxisStyle.copyWith explicitTickValues', () {
    test('produces correct new instance with explicitTickValues', () {
      final original = _baseAxisStyle(explicitTickValues: null);
      final copied = original.copyWith(explicitTickValues: [83, 167, 250]);

      expect(copied.explicitTickValues, equals([83, 167, 250]));
      expect(original.explicitTickValues, isNull);
    });

    test('preserves explicitTickValues when not overridden', () {
      final original = _baseAxisStyle(explicitTickValues: [83, 167, 250]);
      final copied = original.copyWith(maxLabels: 10);

      expect(copied.explicitTickValues, equals([83, 167, 250]));
      expect(copied.maxLabels, equals(10));
    });
  });

  group('AxisStyle equality and hashCode with explicitTickValues', () {
    test('equal when explicitTickValues match', () {
      final a = _baseAxisStyle(explicitTickValues: [83, 167, 250]);
      final b = _baseAxisStyle(explicitTickValues: [83, 167, 250]);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('not equal when explicitTickValues differ', () {
      final a = _baseAxisStyle(explicitTickValues: [83, 167, 250]);
      final b = _baseAxisStyle(explicitTickValues: [100, 200, 300]);

      expect(a, isNot(equals(b)));
    });

    test('not equal when one has null and other has values', () {
      final a = _baseAxisStyle(explicitTickValues: null);
      final b = _baseAxisStyle(explicitTickValues: [83, 167, 250]);

      expect(a, isNot(equals(b)));
    });

    test('equal when both are null', () {
      final a = _baseAxisStyle(explicitTickValues: null);
      final b = _baseAxisStyle(explicitTickValues: null);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });
  });
}
