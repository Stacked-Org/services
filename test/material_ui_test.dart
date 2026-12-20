import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stacked_services/stacked_services.dart';

Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: StackedService.navigatorKey,
      navigatorObservers: [StackedService.routeObserver],
      locale: const Locale('ro'),
      supportedLocales: const [Locale('ro')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const Scaffold(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a standalone Material app can confirm a standard sheet', (
    tester,
  ) async {
    await pumpApp(tester);
    final service = BottomSheetService();
    final result = service.showBottomSheet(title: 'Continue?');
    await tester.pumpAndSettle();
    expect(service.isBottomSheetOpen, isTrue);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect((await result)?.confirmed, isTrue);
    expect(service.isBottomSheetOpen, isFalse);
  });

  testWidgets('custom sheets preserve typed data, label and dismissal', (
    tester,
  ) async {
    await pumpApp(tester);
    final service = BottomSheetService();
    service.setCustomSheetBuilders({
      'pick': (context, request, complete) => TextButton(
            onPressed: () => complete(SheetResponse<int>(data: 42)),
            child: Text(request.data as String),
          ),
    });
    Future<SheetResponse<int>?> open() => service.showCustomSheet<int, String>(
          variant: 'pick',
          data: 'Choose',
          barrierLabel: 'Close picker',
        );
    final selected = open();
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('Choose')))!;
    expect(route.barrierLabel, 'Close picker');
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    expect((await selected)?.data, 42);

    final dismissed = open();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await dismissed, isNull);
    expect(service.isBottomSheetOpen, isFalse);
  });

  testWidgets('a locked sheet clears the keyboard and respects route options',
      (tester) async {
    await pumpApp(tester);
    final service = BottomSheetService();
    final result = service.showBottomSheet(
      title: 'Review',
      barrierDismissible: false,
      enterBottomSheetDuration: const Duration(milliseconds: 350),
      exitBottomSheetDuration: const Duration(milliseconds: 150),
    );
    await tester.pumpAndSettle();
    final title = find.text('Review');
    final route =
        ModalRoute.of(tester.element(title))! as ModalBottomSheetRoute;
    expect(route.enableDrag, isFalse);
    expect(route.transitionDuration, const Duration(milliseconds: 350));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 150));
    final top = tester.getTopLeft(title).dy;
    tester.view.viewInsets =
        FakeViewPadding(bottom: 100 * tester.view.devicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, closeTo(top - 100, 1));
    expect(MediaQuery.viewInsetsOf(tester.element(title)).bottom, 0);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    service.completeSheet(SheetResponse(confirmed: false));
    await tester.pumpAndSettle();
    expect((await result)?.confirmed, isFalse);
  });

  testWidgets('custom dialog returns a typed result', (tester) async {
    await pumpApp(tester);
    final service = DialogService();
    service.registerCustomDialogBuilders({
      'confirm': (context, request, complete) => AlertDialog(
            title: Text(request.data as String),
            actions: [
              TextButton(
                onPressed: () => complete(DialogResponse<int>(data: 7)),
                child: const Text('Save'),
              ),
            ],
          ),
    });
    final result = service.showCustomDialog<int, String>(
      variant: 'confirm',
      data: 'Changes',
    );
    await tester.pumpAndSettle();
    expect(find.text('Changes'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await result)?.data, 7);
  });

  testWidgets('a snackbar accepts a standalone Material action', (
    tester,
  ) async {
    await pumpApp(tester);
    final service = SnackbarService();
    var tapped = false;
    service.showSnackbar(
      message: 'Saved',
      mainButtonTitle: 'Undo',
      onMainButtonTapped: () => tapped = true,
      duration: const Duration(seconds: 3),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    expect(tapped, isTrue);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  for (final platform in DialogPlatform.values) {
    testWidgets('a standalone Material app can confirm a $platform dialog', (
      tester,
    ) async {
      await pumpApp(tester);
      final service = DialogService();
      final result = service.showConfirmationDialog(
        title: 'Continue?',
        dialogPlatform: platform,
      );
      await tester.pumpAndSettle();
      expect(service.isDialogOpen, isTrue);
      await tester.tap(find.text('Ok'));
      await tester.pumpAndSettle();
      expect((await result)?.confirmed, isTrue);
      expect(service.isDialogOpen, isFalse);
    });
  }
}
