import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:jewel_platform/main.dart';
import 'package:jewel_platform/shell/app_shell.dart';
import 'package:jewel_platform/features/admin_dashboard/admin_login_screen.dart';
import 'package:jewel_platform/features/website_builder/published_site_screen.dart';
import 'package:jewel_platform/features/website_builder/site_model.dart';

import 'support/fake_api.dart';

/// Workspace-focused tests pump the shell directly with a fixed area.
Future<void> _enterVendor(WidgetTester tester) async {
  await signInVendor();
  await tester.pumpWidget(
    const MaterialApp(home: AppShell(area: AppArea.vendor)),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterAdmin(WidgetTester tester) async {
  await signInAdmin();
  await tester.pumpWidget(
    const MaterialApp(home: AppShell(area: AppArea.admin)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(useFakeApi);

  // ---- App boot: public company profile at root ----
  testWidgets('App boots on the company profile landing', (tester) async {
    tester.view.physicalSize = const Size(1400, 1200); // wide -> full navbar
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JewelPlatformApp());
    await tester.pumpAndSettle();

    expect(find.text('Jewel Platform'), findsWidgets);
    expect(find.text('Become a Vendor'), findsWidgets);
    expect(find.text('Vendor Login'), findsWidgets);
    // Admin is owner-only now and must NOT appear on the public site.
    expect(find.text('Admin'), findsNothing);
    expect(find.text('Admin Console'), findsNothing);
  });

  // ---- Subscription gate: vendor must subscribe before access ----
  testWidgets('Become a Vendor -> subscription -> vendor workspace', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JewelPlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Become a Vendor').first);
    await tester.pumpAndSettle();

    // Subscription screen
    expect(find.text('Become a Vendor'), findsWidgets);
    expect(find.textContaining('Subscribe to'), findsOneWidget);

    await tester.tap(find.textContaining('Subscribe to'));
    await tester.pumpAndSettle();

    // Business details
    final fields = find.byType(TextFormField);
    for (final (i, text) in [
      'New Shop',
      'Asha Patil',
      '9876543210',
      'long-enough',
      'Pune',
      'MH',
    ].indexed) {
      await tester.enterText(fields.at(i), text);
    }
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();

    // Confirmation dialog -> enter workspace
    expect(find.text('Subscription activated'), findsOneWidget);
    await tester.tap(find.text('Enter Vendor Workspace'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Namaste'), findsOneWidget);
  });

  // ---- Admin workspace boot (separate app, no tab toggle) ----
  testWidgets('Admin workspace opens on the Admin Console', (tester) async {
    tester.view.physicalSize = const Size(1400, 950); // wide -> sidebar shown
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _enterAdmin(tester);
    expect(find.text('Admin Console'), findsWidgets);
    // No Vendor/Admin switch toggle inside the workspace anymore.
    expect(find.text('Vendor Workspace'), findsNothing);
  });

  // ---- Admin login gate (/admin) ----
  testWidgets('Admin login rejects wrong password, accepts the right one', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/admin',
      routes: [
        GoRoute(path: '/', builder: (c, s) => const Scaffold()),
        GoRoute(path: '/admin', builder: (c, s) => const AdminLoginScreen()),
        GoRoute(
          path: '/admin/console',
          builder: (c, s) => const AppShell(area: AppArea.admin),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Admin Console'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'admin',
    );

    // Wrong password -> error, stays on login.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wrong',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Invalid admin'), findsOneWidget);

    // Correct password -> admin console opens.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'right-password',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Vendor Management'), findsWidgets);
  });

  // ---- Mobile: bottom navigation ----
  testWidgets('Mobile bottom nav switches modules', (tester) async {
    tester.view.physicalSize = const Size(420, 900); // phone
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _enterVendor(tester);

    // Bottom nav labels present
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Billing'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    // Tap Billing shortcut -> Billing / POS page (AppBar title updates)
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    expect(find.text('Billing / POS'), findsOneWidget);
  });

  // ---- Mobile: More opens the full menu drawer ----
  testWidgets('Mobile "More" opens the full menu drawer', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _enterVendor(tester);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    // Drawer shows grouped menu entries and the workspace label (no toggle)
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Vendor Workspace'), findsWidgets);
    expect(find.text('Enter as Super Admin'), findsNothing);
  });

  // ---- Wide/web: sidebar navigation ----
  testWidgets('Web sidebar navigates to a module', (tester) async {
    tester.view.physicalSize = const Size(1400, 950); // desktop
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _enterVendor(tester);

    // Sidebar entries visible on wide layout
    expect(find.text('Marketplace'), findsWidgets);
    await tester.tap(find.text('Marketplace').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Connected Vendor Catalogue'), findsOneWidget);
  });

  // ---- Billing flow: add an item ----
  testWidgets('Billing: add item then customer', (tester) async {
    tester.view.physicalSize = const Size(1400, 950);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _enterVendor(tester);

    await tester.tap(find.text('Billing / POS').first);
    await tester.pumpAndSettle();

    expect(find.text('Add Item'), findsOneWidget);
    await tester.tap(find.text('Add Item'));
    await tester.pumpAndSettle();
    // Product picker sheet opens
    expect(find.text('Select Item'), findsOneWidget);
  });

  // ---- Published multi-page website ----
  testWidgets('Website: navbar routes between separate pages', (tester) async {
    tester.view.physicalSize = const Size(1200, 900); // wide -> full navbar
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: PublishedSiteScreen(
          data: SiteData.fromJson(fixture('GET /vendor/website')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Home hero heading from demo data
    expect(find.textContaining('Handcrafted'), findsWidgets);

    // Navigate to Contact page
    await tester.tap(find.text('Contact').first);
    await tester.pumpAndSettle();
    expect(find.text('Visit or Enquire'), findsOneWidget);

    // Navigate to About page
    await tester.tap(find.text('About').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('About Shree Gold Palace'), findsWidgets);
  });
}
