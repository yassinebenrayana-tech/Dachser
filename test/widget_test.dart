import 'package:flutter_test/flutter_test.dart';
import 'package:dachser_coord_app/main.dart';

void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const DachserCoordApp());
    expect(find.text('DACHSER'), findsOneWidget);
  });
}
