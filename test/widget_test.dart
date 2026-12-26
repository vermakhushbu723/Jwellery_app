import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jewel_platform/main.dart';

import 'support/fake_api.dart';

void main() {
  setUp(useFakeApi);

  testWidgets('App boots on the public company profile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const JewelPlatformApp());
    await tester.pumpAndSettle();

    // The marketing landing page should be visible on first load.
    expect(find.text('Jewel Platform'), findsWidgets);
    expect(find.text('Become a Vendor'), findsWidgets);
  });
}
