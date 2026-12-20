import 'package:flutter_test/flutter_test.dart';
import 'package:stacked_services_example/app/app.locator.dart';
import 'package:stacked_services_example/main.dart' as example;

void main() {
  testWidgets('the example can open and confirm a sheet', (tester) async {
    addTearDown(() => locator.reset());
    example.main();
    await tester.pumpAndSettle();
    await tester.tap(find.text('BottomSheet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show Basic Bottom Sheet Alert'));
    await tester.pumpAndSettle();
    expect(find.text('This is my Sheets Title'), findsOneWidget);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(find.text('This is my Sheets Title'), findsNothing);
  });
}
