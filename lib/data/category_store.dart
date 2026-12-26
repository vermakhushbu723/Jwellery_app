import 'package:flutter/material.dart';

import 'api_client.dart';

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
  }) => BusinessCategory(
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
    subcategories: (j['subcategories'] as List?)?.cast<String>() ?? const [],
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

/// Business categories, stored on the server. Every change returns the full,
/// ordered list. Failures throw [ApiException] and leave the list unchanged.
class CategoryStore extends ChangeNotifier {
  CategoryStore._();
  static final CategoryStore instance = CategoryStore._();

  static const _path = '/admin/categories';

  List<BusinessCategory> _items = [];
  bool _loaded = false;

  List<BusinessCategory> get items => List.unmodifiable(_items);
  bool get loaded => _loaded;

  void _use(Json data) {
    _items = [
      for (final c in data['items'] as List) BusinessCategory.fromJson(c),
    ];
    _loaded = true;
    notifyListeners();
  }

  Future<void> load() async => _use(await api.get(_path));

  String newId() => 'cat_${DateTime.now().microsecondsSinceEpoch}';

  Future<void> upsert(BusinessCategory c, {int? index}) async =>
      _use(await api.put('$_path/${c.id}', {...c.toJson(), 'index': ?index}));

  Future<void> remove(String id) async => _use(await api.delete('$_path/$id'));

  /// Re-inserts a category at [index] (used by "Undo" after delete).
  Future<void> restore(BusinessCategory c, int index) =>
      upsert(c, index: index);

  Future<void> toggleActive(String id) async {
    final c = _items.where((e) => e.id == id).firstOrNull;
    if (c != null) await upsert(c.copyWith(active: !c.active));
  }

  Future<void> resetToDefaults() async => _use(await api.post('$_path/reset'));
}
