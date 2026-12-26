import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// A jewellery item listed on the public storefront.
class ShopProduct {
  final String id;
  final String name;
  final String category;
  final String vendor;
  final String city;
  final String image;
  final String purity;
  final double weight; // grams
  final double price;
  final double mrp;
  final double rating;
  final int reviews;
  final String? badge;
  final String description;

  ShopProduct.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      category = j['category'] as String,
      vendor = j['vendor'] as String,
      city = j['city'] as String,
      image = j['image'] as String,
      purity = j['purity'] as String,
      weight = (j['weight'] as num).toDouble(),
      price = (j['price'] as num).toDouble(),
      mrp = (j['mrp'] as num).toDouble(),
      rating = (j['rating'] as num).toDouble(),
      reviews = j['reviews'] as int,
      badge = j['badge'] as String?,
      description = j['description'] as String? ?? '';

  int get discountPct => mrp > price ? ((mrp - price) / mrp * 100).round() : 0;
}

/// Storefront catalogue (from the API) + cart + wishlist. Cart and wishlist
/// persist in shared_preferences (browser localStorage on web).
class ShopStore extends ChangeNotifier {
  ShopStore._();
  static final ShopStore instance = ShopStore._();

  static const _cartKey = 'shop_cart_v1';
  static const _wishKey = 'shop_wishlist_v1';

  // Defaults; the server sends the real values with the catalogue.
  static double gstPct = 3;

  /// Orders at or above this value ship free.
  static double freeShippingAbove = 25000;
  static double shippingFee = 199;

  static const categories = [
    'All',
    'Necklaces',
    'Rings',
    'Bracelets',
    'Earrings',
  ];

  /// Catalogue from the server; empty until [load] has finished.
  static List<ShopProduct> products = const [];

  static ShopProduct? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  final Map<String, int> _cart = {};
  final Set<String> _wishlist = {};
  bool _loaded = false;
  bool _loading = false;

  /// Why the catalogue could not be loaded, if it failed.
  String? error;
  bool get loaded => _loaded;

  /// Cart lines in insertion order (product + quantity).
  List<(ShopProduct, int)> get cartLines => [
    for (final e in _cart.entries)
      if (byId(e.key) case final p?) (p, e.value),
  ];

  List<ShopProduct> get wishlist => [for (final id in _wishlist) ?byId(id)];

  int get cartCount => _cart.values.fold(0, (a, b) => a + b);
  int get wishlistCount => _wishlist.length;
  int qtyOf(String id) => _cart[id] ?? 0;
  bool isWished(String id) => _wishlist.contains(id);

  double get subtotal => cartLines.fold(0, (sum, l) => sum + l.$1.price * l.$2);
  double get savings =>
      cartLines.fold(0, (sum, l) => sum + (l.$1.mrp - l.$1.price) * l.$2);
  double get gst => subtotal * gstPct / 100;
  double get shipping =>
      subtotal == 0 || subtotal >= freeShippingAbove ? 0 : shippingFee;
  double get total => subtotal + gst + shipping;

  /// Loads the catalogue once; [force] fetches fresh prices.
  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    error = null;
    try {
      final data = await api.get('/public/shop/products');
      products = [
        for (final p in data['items'] as List) ShopProduct.fromJson(p),
      ];
      final pricing = data['pricing'];
      gstPct = (pricing['gstPct'] as num).toDouble();
      freeShippingAbove = (pricing['freeShippingAbove'] as num).toDouble();
      shippingFee = (pricing['shippingFee'] as num).toDouble();
      if (!_loaded) await _restore();
      _loaded = true;
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cart = prefs.getString(_cartKey);
      if (cart != null) {
        (jsonDecode(cart) as Map<String, dynamic>).forEach((k, v) {
          if (byId(k) != null && v is int && v > 0) _cart[k] = v;
        });
      }
      for (final id in prefs.getStringList(_wishKey) ?? const <String>[]) {
        if (byId(id) != null) _wishlist.add(id);
      }
    } catch (_) {
      // Storage unavailable (e.g. private mode) — start with empty cart.
    }
  }

  /// Places the order and empties the cart. Returns the order ID.
  Future<String> checkout(Json customer) async {
    try {
      final data = await api.post('/public/shop/orders', {
        ...customer,
        'expectedTotal': total,
        'items': [
          for (final (p, qty) in cartLines) {'id': p.id, 'qty': qty},
        ],
      });
      clearCart();
      return data['orderId'] as String;
    } on ApiException catch (e) {
      // Prices or availability changed: show the current ones.
      if (e.status == 409) await load(force: true);
      rethrow;
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cartKey, jsonEncode(_cart));
      await prefs.setStringList(_wishKey, _wishlist.toList());
    } catch (_) {}
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  void addToCart(String id, [int qty = 1]) {
    _cart[id] = (_cart[id] ?? 0) + qty;
    _changed();
  }

  void setQty(String id, int qty) {
    if (qty <= 0) {
      _cart.remove(id);
    } else {
      _cart[id] = qty;
    }
    _changed();
  }

  void removeFromCart(String id) => setQty(id, 0);

  void toggleWishlist(String id) {
    if (!_wishlist.remove(id)) _wishlist.add(id);
    _changed();
  }

  /// Moves a cart line to the wishlist.
  void saveForLater(String id) {
    _cart.remove(id);
    _wishlist.add(id);
    _changed();
  }

  void moveToCart(String id) {
    _wishlist.remove(id);
    _cart[id] = (_cart[id] ?? 0) + 1;
    _changed();
  }

  void clearCart() {
    _cart.clear();
    _changed();
  }
}
