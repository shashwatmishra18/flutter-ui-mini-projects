import 'package:flutter_test/flutter_test.dart';
import 'package:bmi_calculator_app/main.dart';

void main() {
  testWidgets('BMI calculator app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const BMICalculatorApp());
    expect(find.text('BMI Calculator'), findsOneWidget);
  });
}
