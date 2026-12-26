import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jewel_platform/features/company/company_profile_screen.dart';

import 'support/fake_api.dart';

void main() {
  setUp(useFakeApi);

  testWidgets('Each navbar menu opens its own page', (tester) async {
    tester.view.physicalSize = const Size(2000, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      routes: [
        for (final p in SitePage.values)
          GoRoute(
            path: p.path,
            builder: (c, s) => CompanyProfileScreen(page: p),
          ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('About the software'.toUpperCase()), findsOneWidget);

    final expected = {
      'Features': 'Everything a jeweller needs',
      'Pricing': 'Subscribe to unlock your workspace',
      'How it works': 'From sign-up to selling in 4 steps',
      'Contact': 'Ready to grow your jewellery business?',
    };
    for (final e in expected.entries) {
      await tester.tap(find.text(e.key).first);
      await tester.pumpAndSettle();
      expect(
        router.routeInformationProvider.value.uri.path,
        SitePage.values.firstWhere((p) => p.label == e.key).path,
      );
      expect(find.text(e.value), findsOneWidget);
      // Home-only sections are not on inner pages.
      expect(find.text('About the software'.toUpperCase()), findsNothing);
    }
  });
}
