import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('Quiz app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const QuizApp());
    expect(find.text('Flutter Quiz'), findsOneWidget);
  });
}
