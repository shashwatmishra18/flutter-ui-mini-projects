import 'package:flutter_test/flutter_test.dart';
import 'package:profile_card_app/main.dart';

void main() {
  testWidgets('Profile card app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ProfileCardApp());
    expect(find.text('Alex Johnson'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
  });
}
