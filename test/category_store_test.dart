import 'package:flutter_test/flutter_test.dart';
import 'package:jewel_platform/data/category_store.dart';

import 'support/fake_api.dart';

void main() {
  test('categories: load, add, update, delete, undo', () async {
    useFakeApi();
    await signInAdmin();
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

    // Undo puts a deleted category back in its old place.
    final third = s.items[2];
    await s.remove(third.id);
    await s.restore(third, 2);
    expect(s.items[2].id, third.id);
  });
}
