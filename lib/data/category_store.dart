import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A business vertical managed by the Super Admin (e.g. Gold Jewellery,
/// Cab Booking, Plumber). Everything here is data — no code change is needed
/// to add, edit or remove a category.
class BusinessCategory {
  final String id;
  final String name;
  final String description;
  final String group; // Shopping, Services, Travel, Booking, ...
  final String iconKey; // key into [kCategoryIcons]
  final int colorValue;
  final bool active;
  final List<String> subcategories;

  const BusinessCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.group = 'Other',
    this.iconKey = 'category',
    this.colorValue = 0xFF6A1B2A,
    this.active = true,
    this.subcategories = const [],
  });

  IconData get icon => kCategoryIcons[iconKey] ?? Icons.category_rounded;
  Color get color => Color(colorValue);

  BusinessCategory copyWith({
    String? name,
    String? description,
    String? group,
    String? iconKey,
    int? colorValue,
    bool? active,
    List<String>? subcategories,
  }) =>
      BusinessCategory(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        group: group ?? this.group,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        active: active ?? this.active,
        subcategories: subcategories ?? this.subcategories,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'group': group,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'active': active,
        'subcategories': subcategories,
      };

  factory BusinessCategory.fromJson(Map<String, dynamic> j) => BusinessCategory(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        description: j['description'] as String? ?? '',
        group: j['group'] as String? ?? 'Other',
        iconKey: j['iconKey'] as String? ?? 'category',
        colorValue: j['colorValue'] as int? ?? 0xFF6A1B2A,
        active: j['active'] as bool? ?? true,
        subcategories:
            (j['subcategories'] as List?)?.cast<String>() ?? const [],
      );
}

/// Icons the admin can pick from. Kept as const references so Flutter's
/// icon tree-shaking still works on web builds.
const Map<String, IconData> kCategoryIcons = {
  'category': Icons.category_rounded,
  'diamond': Icons.diamond_rounded,
  'food': Icons.fastfood_rounded,
  'grocery': Icons.local_grocery_store_rounded,
  'cab': Icons.local_taxi_rounded,
  'delivery': Icons.delivery_dining_rounded,
  'recharge': Icons.phone_android_rounded,
  'hall': Icons.villa_rounded,
  'event': Icons.celebration_rounded,
  'electrician': Icons.electrical_services_rounded,
  'plumber': Icons.plumbing_rounded,
  'ac': Icons.ac_unit_rounded,
  'photo': Icons.photo_camera_rounded,
  'video': Icons.videocam_rounded,
  'bus': Icons.directions_bus_rounded,
  'train': Icons.train_rounded,
  'flight': Icons.flight_rounded,
  'salon': Icons.content_cut_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'hotel': Icons.hotel_rounded,
  'health': Icons.local_hospital_rounded,
  'education': Icons.school_rounded,
  'fitness': Icons.fitness_center_rounded,
  'car': Icons.car_repair_rounded,
  'home': Icons.home_repair_service_rounded,
  'cleaning': Icons.cleaning_services_rounded,
  'pet': Icons.pets_rounded,
  'bill': Icons.receipt_long_rounded,
  'store': Icons.storefront_rounded,
  'other': Icons.widgets_rounded,
};

/// Colours the admin can pick from.
const List<int> kCategoryColors = [
  0xFF6A1B2A, // burgundy
  0xFFC9A227, // gold
  0xFF263B35, // dark green
  0xFFB64B45, // muted red
  0xFFCB8A14, // amber
  0xFF1F5FA8, // blue
  0xFF6B3FA0, // purple
  0xFF0E7C7B, // teal
  0xFFD2552B, // orange
  0xFF3B3B3B, // charcoal
];

const List<String> kCategoryGroups = [
  'Shopping',
  'Food & Grocery',
  'Travel & Tickets',
  'Booking',
  'Home Services',
  'Events & Media',
  'Utilities',
  'Other',
];

/// App-wide store for business categories, persisted locally
/// (browser localStorage on web). Swap [_load]/[_save] for API calls once
/// a backend exists — the UI will not need to change.
class CategoryStore extends ChangeNotifier {
  CategoryStore._();
  static final CategoryStore instance = CategoryStore._();

  static const _prefsKey = 'business_categories_v1';

  List<BusinessCategory> _items = [];
  bool _loaded = false;

  List<BusinessCategory> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) {
      _items = List.of(_seed);
    } else {
      try {
        _items = (jsonDecode(raw) as List)
            .map((e) => BusinessCategory.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _items = List.of(_seed);
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _prefsKey, jsonEncode(_items.map((e) => e.toJson()).toList()));
  }

  String newId() => 'cat_${DateTime.now().microsecondsSinceEpoch}';

  Future<void> upsert(BusinessCategory c) async {
    final i = _items.indexWhere((e) => e.id == c.id);
    if (i == -1) {
      _items.add(c);
    } else {
      _items[i] = c;
    }
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
  }

  /// Re-inserts a category at [index] (used by "Undo" after delete).
  Future<void> restore(BusinessCategory c, int index) async {
    _items.insert(index.clamp(0, _items.length), c);
    notifyListeners();
    await _save();
  }

  Future<void> toggleActive(String id) async {
    final i = _items.indexWhere((e) => e.id == id);
    if (i == -1) return;
    _items[i] = _items[i].copyWith(active: !_items[i].active);
    notifyListeners();
    await _save();
  }

  Future<void> resetToDefaults() async {
    _items = List.of(_seed);
    notifyListeners();
    await _save();
  }

  static const List<BusinessCategory> _seed = [
    BusinessCategory(
      id: 'gold_jewellery',
      name: 'Real Gold Jewellery',
      description: 'Verified gold, silver & diamond jewellery sellers.',
      group: 'Shopping',
      iconKey: 'diamond',
      colorValue: 0xFFC9A227,
      subcategories: ['Bangles', 'Rings', 'Chains', 'Earrings', 'Necklaces'],
    ),
    BusinessCategory(
      id: 'food_delivery',
      name: 'Food Delivery',
      description: 'Restaurants and quick grocery delivery.',
      group: 'Food & Grocery',
      iconKey: 'food',
      colorValue: 0xFFD2552B,
      subcategories: ['Restaurants', 'Groceries', 'Bakery', 'Sweets'],
    ),
    BusinessCategory(
      id: 'shopping',
      name: 'BgKart Shopping',
      description: 'Multi-vendor online shopping marketplace.',
      group: 'Shopping',
      iconKey: 'shopping',
      colorValue: 0xFF1F5FA8,
      subcategories: ['Electronics', 'Fashion', 'Home', 'Beauty', 'Toys'],
    ),
    BusinessCategory(
      id: 'cab_booking',
      name: 'Cab Booking',
      description: 'City rides, outstation and rentals.',
      group: 'Travel & Tickets',
      iconKey: 'cab',
      colorValue: 0xFFCB8A14,
      subcategories: ['Mini', 'Sedan', 'SUV', 'Auto', 'Bike'],
    ),
    BusinessCategory(
      id: 'delivery_partner',
      name: 'Delivery Partner',
      description: 'Onboard riders for parcel and order delivery.',
      group: 'Food & Grocery',
      iconKey: 'delivery',
      colorValue: 0xFF0E7C7B,
      subcategories: ['Bike Rider', 'Cycle Rider', 'Tempo'],
    ),
    BusinessCategory(
      id: 'mobile_recharge',
      name: 'Mobile Recharge',
      description: 'Prepaid, postpaid, DTH and bill payments.',
      group: 'Utilities',
      iconKey: 'recharge',
      colorValue: 0xFF6B3FA0,
      subcategories: ['Prepaid', 'Postpaid', 'DTH', 'Electricity Bill'],
    ),
    BusinessCategory(
      id: 'marriage_hall',
      name: 'Marriage Hall Booking',
      description: 'Banquet halls, lawns and wedding venues.',
      group: 'Booking',
      iconKey: 'hall',
      colorValue: 0xFF6A1B2A,
      subcategories: ['Banquet Hall', 'Lawn', 'Resort', 'Farm House'],
    ),
    BusinessCategory(
      id: 'event_organiser',
      name: 'Event Organiser',
      description: 'Weddings, birthdays and corporate events.',
      group: 'Events & Media',
      iconKey: 'event',
      colorValue: 0xFFB64B45,
      subcategories: ['Wedding', 'Birthday', 'Corporate', 'Decoration'],
    ),
    BusinessCategory(
      id: 'electrician',
      name: 'Electrician',
      description: 'Wiring, fittings and electrical repairs.',
      group: 'Home Services',
      iconKey: 'electrician',
      colorValue: 0xFFCB8A14,
      subcategories: ['Wiring', 'Fan / Light', 'Inverter', 'Switchboard'],
    ),
    BusinessCategory(
      id: 'plumber',
      name: 'Plumber',
      description: 'Leakage, fittings and bathroom work.',
      group: 'Home Services',
      iconKey: 'plumber',
      colorValue: 0xFF1F5FA8,
      subcategories: ['Leakage', 'Tap / Fitting', 'Water Tank', 'Drainage'],
    ),
    BusinessCategory(
      id: 'ac_repair',
      name: 'AC Repairing',
      description: 'AC service, gas refill and installation.',
      group: 'Home Services',
      iconKey: 'ac',
      colorValue: 0xFF0E7C7B,
      subcategories: ['Service', 'Gas Refill', 'Installation', 'Repair'],
    ),
    BusinessCategory(
      id: 'photography',
      name: 'Photography',
      description: 'Wedding, pre-wedding and product shoots.',
      group: 'Events & Media',
      iconKey: 'photo',
      colorValue: 0xFF3B3B3B,
      subcategories: ['Wedding', 'Pre-Wedding', 'Product', 'Portrait'],
    ),
    BusinessCategory(
      id: 'videography',
      name: 'Videography',
      description: 'Cinematic wedding films and event videos.',
      group: 'Events & Media',
      iconKey: 'video',
      colorValue: 0xFF6B3FA0,
      subcategories: ['Wedding Film', 'Drone', 'Event', 'Reels'],
    ),
    BusinessCategory(
      id: 'bus_ticket',
      name: 'Bus Ticket Booking',
      description: 'Intercity AC / non-AC bus tickets.',
      group: 'Travel & Tickets',
      iconKey: 'bus',
      colorValue: 0xFFD2552B,
      subcategories: ['AC Sleeper', 'Non-AC', 'Volvo', 'Seater'],
    ),
    BusinessCategory(
      id: 'train_ticket',
      name: 'Train Ticket',
      description: 'Train ticket booking and PNR status.',
      group: 'Travel & Tickets',
      iconKey: 'train',
      colorValue: 0xFF263B35,
      subcategories: ['Sleeper', '3AC', '2AC', 'Tatkal'],
    ),
    BusinessCategory(
      id: 'salon',
      name: 'Salon Booking',
      description: 'Salon, spa and beauty parlour appointments.',
      group: 'Booking',
      iconKey: 'salon',
      colorValue: 0xFFB64B45,
      subcategories: ['Haircut', 'Spa', 'Bridal Makeup', 'Grooming'],
    ),
  ];
}
