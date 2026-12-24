import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_images.dart';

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

  const ShopProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.vendor,
    required this.city,
    required this.image,
    required this.purity,
    required this.weight,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviews,
    this.badge,
    required this.description,
  });

  int get discountPct => mrp > price ? ((mrp - price) / mrp * 100).round() : 0;
}

/// Storefront catalogue + cart + wishlist. Cart and wishlist persist in
/// shared_preferences (browser localStorage on web).
class ShopStore extends ChangeNotifier {
  ShopStore._();
  static final ShopStore instance = ShopStore._();

  static const _cartKey = 'shop_cart_v1';
  static const _wishKey = 'shop_wishlist_v1';

  /// GST on jewellery in India.
  static const gstPct = 3.0;

  /// Orders at or above this value ship free.
  static const freeShippingAbove = 25000.0;
  static const shippingFee = 199.0;

  static const categories = [
    'All',
    'Necklaces',
    'Rings',
    'Bracelets',
    'Earrings',
  ];

  static const List<ShopProduct> products = [
    ShopProduct(
      id: 'P101',
      name: 'Pearl Strand Necklace',
      category: 'Necklaces',
      vendor: 'Shree Gold Palace',
      city: 'Jaipur',
      image: AppImages.hero1,
      purity: '22K Gold clasp',
      weight: 18.5,
      price: 86500,
      mrp: 92000,
      rating: 4.8,
      reviews: 126,
      badge: 'Bestseller',
      description:
          'Hand-knotted freshwater pearls with a 22K gold rose clasp. Comes in a velvet gift box.',
    ),
    ShopProduct(
      id: 'P102',
      name: 'Solitaire Diamond Ring',
      category: 'Rings',
      vendor: 'Anmol Designs',
      city: 'Indore',
      image: AppImages.hero2,
      purity: '18K White Gold',
      weight: 4.2,
      price: 68500,
      mrp: 74000,
      rating: 4.9,
      reviews: 88,
      badge: 'New',
      description:
          'A 0.40 ct certified solitaire with a pavé halo and band. Free resizing within 30 days.',
    ),
    ShopProduct(
      id: 'P103',
      name: 'Gold Link Bracelet',
      category: 'Bracelets',
      vendor: 'Kalyan Silver House',
      city: 'Kochi',
      image: AppImages.bangles,
      purity: '22K Gold',
      weight: 21.0,
      price: 132000,
      mrp: 140000,
      rating: 4.7,
      reviews: 64,
      description:
          'Bold hand-finished cable links with a secure box clasp. BIS hallmarked.',
    ),
    ShopProduct(
      id: 'P104',
      name: 'Blue Heart Drop Earrings',
      category: 'Earrings',
      vendor: 'Meena Jewellers',
      city: 'Surat',
      image: AppImages.earrings,
      purity: '18K Gold',
      weight: 3.6,
      price: 24900,
      mrp: 26800,
      rating: 4.6,
      reviews: 152,
      badge: 'Trending',
      description:
          'Sapphire-blue heart crystals on slim 18K gold hooks — light enough for daily wear.',
    ),
    ShopProduct(
      id: 'P105',
      name: 'Delicate Gold Chain Necklace',
      category: 'Necklaces',
      vendor: 'Royal Chains Co.',
      city: 'Mumbai',
      image: AppImages.hero3,
      purity: '22K Gold',
      weight: 6.8,
      price: 46500,
      mrp: 49000,
      rating: 4.8,
      reviews: 41,
      description:
          'A fine everyday chain with a tiny gem accent. Adjustable length, lifetime polish service.',
    ),
    ShopProduct(
      id: 'P106',
      name: 'Twisted Gold Hoops (Pair)',
      category: 'Rings',
      vendor: 'Shree Gold Palace',
      city: 'Jaipur',
      image: AppImages.ring,
      purity: '22K Gold',
      weight: 7.4,
      price: 49900,
      mrp: 54000,
      rating: 4.5,
      reviews: 73,
      description:
          'Chunky twisted hoops with a mirror finish. Free engraving inside.',
    ),
    ShopProduct(
      id: 'P107',
      name: 'Gold Pendant Chain',
      category: 'Necklaces',
      vendor: 'Kalyan Silver House',
      city: 'Kochi',
      image: AppImages.shop,
      purity: 'Gold-plated 925 Silver',
      weight: 12.0,
      price: 6400,
      mrp: 7800,
      rating: 4.4,
      reviews: 210,
      badge: 'Sale',
      description:
          'Gold-plated sterling silver chain with a stone-set open pendant. Hypoallergenic.',
    ),
    ShopProduct(
      id: 'P108',
      name: 'Sapphire Statement Earrings',
      category: 'Earrings',
      vendor: 'Anmol Designs',
      city: 'Indore',
      image: AppImages.necklace,
      purity: '18K White Gold',
      weight: 11.2,
      price: 158000,
      mrp: 168000,
      rating: 4.7,
      reviews: 97,
      badge: 'New',
      description:
          'Pear-cut blue sapphires framed by baguette and marquise crystals. Statement bridal pair.',
    ),
  ];

  static ShopProduct? byId(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  final Map<String, int> _cart = {};
  final Set<String> _wishlist = {};
  bool _loaded = false;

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

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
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
      notifyListeners();
    } catch (_) {
      // Storage unavailable (e.g. private mode) — start with empty cart.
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
