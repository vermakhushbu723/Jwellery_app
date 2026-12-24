import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jewel_platform/data/shop_store.dart';
import 'package:jewel_platform/features/company/company_profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ShopStore.instance.clearCart();
    for (final p in ShopStore.instance.wishlist) {
      ShopStore.instance.toggleWishlist(p.id);
    }
  });

  test('cart totals include GST and free shipping threshold', () {
    final s = ShopStore.instance;
    s.addToCart('P107'); // ₹6,400 — below free-shipping threshold
    expect(s.cartCount, 1);
    expect(s.subtotal, 6400);
    expect(s.gst, 192);
    expect(s.shipping, ShopStore.shippingFee);
    s.setQty('P107', 5); // ₹32,000 — free shipping
    expect(s.shipping, 0);
    expect(s.total, 32000 + 960);
    s.saveForLater('P107');
    expect(s.cartCount, 0);
    expect(s.isWished('P107'), isTrue);
    s.moveToCart('P107');
    expect(s.qtyOf('P107'), 1);
    expect(s.isWished('P107'), isFalse);
  });

  testWidgets('shop: wishlist, add to cart, checkout', (tester) async {
    tester.view.physicalSize = const Size(2000, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      initialLocation: '/shop',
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

    // All products are listed, 3 per row on desktop.
    expect(find.text('Add to Cart'), findsNWidgets(ShopStore.products.length));

    await tester.tap(find.byTooltip('Add to wishlist').first);
    await tester.pumpAndSettle();
    expect(ShopStore.instance.wishlistCount, 1);

    await tester.tap(find.text('Add to Cart').first);
    await tester.pumpAndSettle();
    expect(ShopStore.instance.cartCount, 1);
    expect(find.text('Go to Cart'), findsOneWidget);

    // Category filter.
    await tester.tap(find.text('Rings'));
    await tester.pumpAndSettle();
    expect(find.text('2 products'), findsOneWidget);

    // Cart page via navbar icon.
    await tester.tap(find.byTooltip('Cart'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/cart');
    expect(find.text('Order Summary'), findsOneWidget);

    await tester.tap(find.text('Proceed to Checkout'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test Buyer');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(2), 'MI Road, Jaipur');
    await tester.enterText(fields.at(3), '302001');
    await tester.tap(find.textContaining('Place Order'));
    await tester.pumpAndSettle();
    expect(find.text('Order placed!'), findsOneWidget);
    expect(ShopStore.instance.cartCount, 0);
  });
}
