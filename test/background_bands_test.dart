import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_line_chart/simple_line_chart.dart';

void main() {
  group('HorizontalBand', () {
    test('equality is by field values', () {
      const a = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'Good',
      );
      const b = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'Good',
      );
      const c = HorizontalBand(
        yStart: 0,
        yEnd: 51,
        color: Color(0xFF00FF00),
        insetLabel: 'Good',
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('yMin/yMax normalize regardless of yStart/yEnd order', () {
      const a = HorizontalBand(yStart: 100, yEnd: 50, color: Color(0xFF000000));
      expect(a.yMin, equals(50));
      expect(a.yMax, equals(100));
    });

    test('insetLabel is optional', () {
      const a = HorizontalBand(yStart: 0, yEnd: 50, color: Color(0xFF00FF00));
      expect(a.insetLabel, isNull);
    });
  });

  group('LineChartStyle backgroundBands', () {
    testWidgets('copyWith preserves existing bands when not overridden', (
      tester,
    ) async {
      final style = await _styleFromTheme(tester);
      final bands = <HorizontalBand>[
        const HorizontalBand(
          yStart: 0,
          yEnd: 50,
          color: Color(0xFF00FF00),
          insetLabel: 'Good',
        ),
      ];
      final styled = style.copyWith(backgroundBands: bands);
      expect(styled.backgroundBands, same(bands));

      // Copying again without touching backgroundBands must keep them.
      final again = styled.copyWith(animationDuration: Duration.zero);
      expect(again.backgroundBands, same(bands));
    });

    testWidgets('copyWith can replace bands with a new list', (tester) async {
      final style = await _styleFromTheme(tester);
      final first = <HorizontalBand>[
        const HorizontalBand(yStart: 0, yEnd: 50, color: Color(0xFF00FF00)),
      ];
      final second = <HorizontalBand>[
        const HorizontalBand(yStart: 100, yEnd: 150, color: Color(0xFFFF0000)),
      ];
      final styled = style
          .copyWith(backgroundBands: first)
          .copyWith(backgroundBands: second);
      expect(styled.backgroundBands, same(second));
    });

    testWidgets('equality includes backgroundBands', (tester) async {
      final style = await _styleFromTheme(tester);
      final bands = <HorizontalBand>[
        const HorizontalBand(yStart: 0, yEnd: 50, color: Color(0xFF00FF00)),
      ];
      final a = style.copyWith(backgroundBands: bands);
      final b = style.copyWith(
        backgroundBands: [
          const HorizontalBand(yStart: 0, yEnd: 50, color: Color(0xFF00FF00)),
        ],
      );
      final c = style.copyWith(
        backgroundBands: [
          const HorizontalBand(yStart: 0, yEnd: 100, color: Color(0xFF00FF00)),
        ],
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });

  group('LineChart rendering with backgroundBands', () {
    testWidgets('renders without bands (backwards compatible)', (tester) async {
      await tester.pumpWidget(_wrap(_chart(bands: null)));
      // If bands rendering broke the widget tree, pumping would throw.
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders with an empty bands list', (tester) async {
      await tester.pumpWidget(_wrap(_chart(bands: const [])));
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders with a single band', (tester) async {
      await tester.pumpWidget(
        _wrap(
          _chart(
            bands: const [
              HorizontalBand(
                yStart: 0,
                yEnd: 50,
                color: Color(0xFF00FF00),
                insetLabel: 'Good',
              ),
            ],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders with multiple stacked bands', (tester) async {
      await tester.pumpWidget(
        _wrap(
          _chart(
            bands: const [
              HorizontalBand(
                yStart: 0,
                yEnd: 50,
                color: Color(0xFF00FF00),
                insetLabel: 'Good',
              ),
              HorizontalBand(
                yStart: 50,
                yEnd: 100,
                color: Color(0xFFFFFF00),
                insetLabel: 'Moderate',
              ),
              HorizontalBand(
                yStart: 100,
                yEnd: 150,
                color: Color(0xFFFFA500),
                insetLabel: 'Poor',
              ),
            ],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders when a band falls outside the visible y-range', (
      tester,
    ) async {
      // Chart data is bounded to 0..40, band extends to 100. Renderer must
      // clip and not throw.
      await tester.pumpWidget(
        _wrap(
          _chart(
            bands: const [
              HorizontalBand(
                yStart: 60,
                yEnd: 100,
                color: Color(0xFFFF0000),
                insetLabel: 'Off-scale',
              ),
            ],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders with a per-band textStyle', (tester) async {
      await tester.pumpWidget(
        _wrap(
          _chart(
            bands: const [
              HorizontalBand(
                yStart: 0,
                yEnd: 50,
                color: Color(0xFF00FF00),
                insetLabel: 'Custom',
                textStyle: TextStyle(
                  color: Color(0xFF002200),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
    });

    testWidgets('renders with showLabelChip: false', (tester) async {
      await tester.pumpWidget(
        _wrap(
          _chart(
            bands: const [
              HorizontalBand(
                yStart: 0,
                yEnd: 50,
                color: Color(0xFF00FF00),
                insetLabel: 'No Chip',
                showLabelChip: false,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(LineChart), findsOneWidget);
    });
  });

  group('HorizontalBand new style fields', () {
    test('showLabelChip defaults to true', () {
      const b = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
      );
      expect(b.showLabelChip, isTrue);
    });

    test('textStyle defaults to null', () {
      const b = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
      );
      expect(b.textStyle, isNull);
    });

    test('equality differentiates on textStyle', () {
      const a = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
      );
      const b = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
        textStyle: TextStyle(fontSize: 14),
      );
      expect(a, isNot(equals(b)));
    });

    test('equality differentiates on showLabelChip', () {
      const a = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
      );
      const b = HorizontalBand(
        yStart: 0,
        yEnd: 50,
        color: Color(0xFF00FF00),
        insetLabel: 'x',
        showLabelChip: false,
      );
      expect(a, isNot(equals(b)));
    });
  });
}

Future<LineChartStyle> _styleFromTheme(WidgetTester tester) async {
  LineChartStyle? captured;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (ctx) {
          captured = LineChartStyle.fromTheme(ctx);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return captured!;
}

Widget _wrap(Widget child) => MaterialApp(
  home: Scaffold(
    // Height leaves room for the chart's internal legend row below the
    // series area.
    body: Center(child: SizedBox(width: 400, height: 300, child: child)),
  ),
);

Widget _chart({required List<HorizontalBand>? bands}) {
  return Builder(
    builder: (context) {
      final base = LineChartStyle.fromTheme(context);
      final style = bands == null
          ? base
          : base.copyWith(backgroundBands: bands);
      final data = LineChartData(
        datasets: [
          Dataset(
            label: 'sample',
            dataPoints: [
              DataPoint(x: 0, y: 10),
              DataPoint(x: 1, y: 20),
              DataPoint(x: 2, y: 30),
              DataPoint(x: 3, y: 40),
            ],
          ),
        ],
      );
      return LineChart(style: style, data: data, seriesHeight: 200);
    },
  );
}
