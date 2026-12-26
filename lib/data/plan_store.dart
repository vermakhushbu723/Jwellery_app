import 'package:flutter/foundation.dart';

import '../core/format.dart';
import 'api_client.dart';

/// A subscription plan offered before a vendor is granted workspace access.
class SubPlan {
  final String id;
  final String name;
  final String price;
  final String period;
  final String tagline;
  final List<String> features;
  final bool popular;

  SubPlan.fromJson(Json j)
    : id = j['id'] as String,
      name = j['name'] as String,
      price = Fmt.money(j['price'] as num),
      period = switch (j['months'] as int) {
        0 => ' lifetime',
        1 => '/month',
        final n => '/$n months',
      },
      tagline = j['tagline'] as String? ?? '',
      features = (j['features'] as List).cast<String>(),
      popular = j['popular'] as bool? ?? false;
}

/// Sign-up plans for the pricing and "Become a Vendor" pages.
class PlanStore extends ChangeNotifier {
  PlanStore._();
  static final PlanStore instance = PlanStore._();

  List<SubPlan> plans = const [];
  String? error;

  Future<void> load() async {
    error = null;
    try {
      final data = await api.get('/public/plans');
      plans = [for (final p in data['items'] as List) SubPlan.fromJson(p)];
    } on ApiException catch (e) {
      error = e.message;
    }
    notifyListeners();
  }
}
