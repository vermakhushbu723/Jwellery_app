import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_platform/data/category_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('categories: seed, add, update, delete, persist', () async {
    SharedPreferences.setMockInitialValues({});
    final s = CategoryStore.instance;
    await s.load();
    final seeded = s.items.length;
    expect(seeded, greaterThanOrEqualTo(16));

    final c = BusinessCategory(id: s.newId(), name: 'Pet Care', iconKey: 'pet');
    await s.upsert(c);
    expect(s.items.length, seeded + 1);

    await s.upsert(c.copyWith(name: 'Pet Grooming', subcategories: ['Bath']));
    expect(s.items.last.name, 'Pet Grooming');
    expect(s.items.last.subcategories, ['Bath']);

    await s.toggleActive(c.id);
    expect(s.items.last.active, isFalse);

    await s.remove(c.id);
    expect(s.items.length, seeded);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('business_categories_v1'), isNotNull);
  });
}
