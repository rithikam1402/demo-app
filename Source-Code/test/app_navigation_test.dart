import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('navigates from WelcomeScreen to HomeScreen and ColouringScreen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ColourCalmApp());
    expect(find.text('ColourCalm'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Good day, take a breath'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Start Colouring'));
    await tester.pumpAndSettle();

    expect(find.text('Choose a Page'), findsOneWidget);
    expect(find.text('Lotus Mandala'), findsOneWidget);
  });
}
