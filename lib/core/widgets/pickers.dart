import '../../data/api_client.dart';

/// Dropdown options (id -> label) of the vendor's customers.
Future<Map<String, String>> customerOptions() async {
  final data = await api.get('/vendor/customers');
  return {
    for (final c in data['items'] as List)
      c['id'] as String: '${c['name']} · ${c['mobile']}',
  };
}

/// Dropdown options (id -> label) of the vendor's stock items.
Future<Map<String, String>> productOptions() async {
  final data = await api.get('/vendor/products');
  return {
    for (final p in data['items'] as List)
      p['id'] as String: '${p['sku']} · ${p['name']}',
  };
}
