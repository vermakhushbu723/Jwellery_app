import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_platform/core/widgets/feature_page.dart';
import 'package:jewel_platform/data/session_store.dart';
import 'package:jewel_platform/features/vendor_dashboard/vendor_login_screen.dart';
import 'package:jewel_platform/shell/app_shell.dart';

import 'support/fake_api.dart';

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() async {
    useFakeApi();
    await signInVendor();
    await signInAdmin();
  });

  // Every menu page renders real API data, on desktop and on a phone.
  for (final (area, groups) in [
    (AppArea.vendor, kVendorGroups),
    (AppArea.admin, kAdminGroups),
  ]) {
    for (final entry in [for (final g in groups) ...g.entries]) {
      for (final size in const [Size(1400, 1000), Size(420, 900)]) {
        testWidgets('${area.name} · ${entry.label} · ${size.width}', (
          tester,
        ) async {
          _size(tester, size);
          await tester.pumpWidget(
            MaterialApp(home: Scaffold(body: entry.page)),
          );
          await tester.pumpAndSettle();
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(find.text('Retry'), findsNothing);
          expect(find.textContaining('No fixture'), findsNothing);
        });
      }
    }
  }

  testWidgets('server down shows Retry, and Retry recovers', (tester) async {
    useFakeApi(offline: true);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: kVendorGroups[1].entries[1].page)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Cannot reach the server'), findsOneWidget);
    useFakeApi();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Sunita Agarwal'), findsOneWidget);
  });

  testWidgets('row menu, statement and report open', (tester) async {
    _size(tester, const Size(1400, 2000));
    await tester.pumpWidget(
      const MaterialApp(home: AppShell(area: AppArea.vendor)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Customers').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Sunita Agarwal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Invoice INV-'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports & Accounts').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stock Report'));
    await tester.pumpAndSettle();
    expect(find.text('BNG-22K-001'), findsOneWidget);
  });

  testWidgets('billing saves an invoice through the API', (tester) async {
    _size(tester, const Size(1400, 1400));
    await tester.pumpWidget(
      const MaterialApp(home: AppShell(area: AppArea.vendor)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Bill')); // dashboard quick action
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sunita Agarwal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Antique Gold Bangles (Pair)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Generate Invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice Saved'), findsOneWidget);
    expect(find.textContaining('INV-20482'), findsOneWidget);
    expect(requests, contains('POST /vendor/billing'));
  });

  testWidgets('logging out leaves the workspace', (tester) async {
    _size(tester, const Size(1400, 1000));
    await tester.pumpWidget(const MaterialApp(home: VendorLoginScreen()));
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const AppShell(area: AppArea.vendor),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.byType(RecordList), findsNothing);
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    expect(SessionStore.vendor.signedIn, isFalse);
    expect(find.text('Sign in to your workspace'), findsOneWidget);
  });
}
