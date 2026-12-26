import 'api_client.dart';

double _d(dynamic v) => (v as num).toDouble();

/// A stock item of the signed-in vendor.
class Product {
  final String id;
  final String sku;
  final String name;
  final String category;
  final String metal; // Gold 22K, Silver, etc.
  final double grossWeight; // grams
  final double netWeight;
  final String purity;
  final int quantity;
  final int reserved;
  final double ratePerGram;
  final double makingChargePct;
  final String status; // draft, active, inactive

  Product.fromJson(Json j)
    : id = j['id'] as String,
      sku = j['sku'] as String,
      name = j['name'] as String,
      category = j['category'] as String,
      metal = j['metal'] as String,
      grossWeight = _d(j['grossWeight']),
      netWeight = _d(j['netWeight']),
      purity = j['purity'] as String,
      quantity = j['quantity'] as int,
      reserved = j['reserved'] as int,
      ratePerGram = _d(j['ratePerGram']),
      makingChargePct = _d(j['makingChargePct']),
      status = j['status'] as String;

  int get available => quantity - reserved;
  bool get lowStock => available <= 3;
}

class Customer {
  final String id;
  final String code;
  final String name;
  final String mobile;
  final String city;
  final double totalPurchase;
  final double outstanding;
  final double advance;
  final DateTime? lastPurchase;

  Customer.fromJson(Json j)
    : id = j['id'] as String,
      code = j['code'] as String,
      name = j['name'] as String,
      mobile = j['mobile'] as String,
      city = j['city'] as String? ?? '',
      totalPurchase = _d(j['totalPurchase']),
      outstanding = _d(j['outstanding']),
      advance = _d(j['advance']),
      lastPurchase = j['lastPurchase'] == null
          ? null
          : DateTime.parse(j['lastPurchase'] as String).toLocal();
}

/// A single line on a bill. The server recalculates every amount on save.
class BillLine {
  final Product product;
  int qty;
  double ratePerGram;
  double makingChargePct;
  double otherCharge; // fixed rupee amount
  double discount; // rupee amount

  BillLine({
    required this.product,
    this.qty = 1,
    required this.ratePerGram,
    required this.makingChargePct,
    this.otherCharge = 0,
    this.discount = 0,
  });

  double get metalValue => product.netWeight * ratePerGram * qty;
  double get makingCharge => metalValue * (makingChargePct / 100);
  double get lineSubtotal => metalValue + makingCharge + otherCharge - discount;

  Json toJson() => {
    'productId': product.id,
    'qty': qty,
    'ratePerGram': ratePerGram,
    'makingChargePct': makingChargePct,
    'otherCharge': otherCharge,
    'discount': discount,
  };
}
