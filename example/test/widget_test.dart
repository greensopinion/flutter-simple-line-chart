import 'package:flutter_test/flutter_test.dart';
import 'package:simple_line_chart/simple_line_chart.dart';
import 'package:simple_line_chart_example/main.dart';

void main() {
  testWidgets('renders the line chart', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
  });
}
