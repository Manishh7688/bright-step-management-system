import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:brightsteps_clinic/app/app.dart';

void main() {
  testWidgets('BrightStepsApp renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: BrightStepsApp()));
    await tester.pumpAndSettle();

    expect(find.text('Bright Steps'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
