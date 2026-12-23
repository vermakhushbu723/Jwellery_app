// Lightweight domain models for the prototype (mock-data backed).
// These mirror the "Core Data Entities" section of the PRD at a high level.

enum KycStatus { pending, approved, rejected, moreInfo }

enum BusinessType { wholesaler, retailer, individual }

enum StockStatus { draft, active, outOfStock, inactive, archived }

enum ChequeStatus { received, deposited, cleared, bounced, cancelled, pending }

enum OrderStatus {
  requested,
  accepted,
  rejected,
  partiallyFulfilled,
  ready,
  dispatched,
  delivered,
  cancelled,
}

class Vendor {
  final String id;
  final String businessName;
  final String ownerName;
  final BusinessType type;
  final String city;
  final String state;
  final KycStatus kyc;
  final String plan;
  final bool active;

  const Vendor({
    required this.id,
    required this.businessName,
    required this.ownerName,
    required this.type,
    required this.city,
    required this.state,
    required this.kyc,
    required this.plan,
    this.active = true,
  });
}

class Product {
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
  final StockStatus status;

  const Product({
    required this.sku,
    required this.name,
    required this.category,
    required this.metal,
    required this.grossWeight,
    required this.netWeight,
    required this.purity,
    required this.quantity,
    required this.reserved,
    required this.ratePerGram,
    required this.makingChargePct,
    required this.status,
  });

  int get available => quantity - reserved;
  bool get lowStock => available <= 3;
}

class Customer {
  final String id;
  final String name;
  final String mobile;
  final String city;
  final double totalPurchase;
  final double outstanding;
  final DateTime lastPurchase;

  const Customer({
    required this.id,
    required this.name,
    required this.mobile,
    required this.city,
    required this.totalPurchase,
    required this.outstanding,
    required this.lastPurchase,
  });
}

class VendorOrder {
  final String id;
  final String counterpartVendor;
  final String item;
  final int qty;
  final double value;
  final OrderStatus status;
  final DateTime date;

  const VendorOrder({
    required this.id,
    required this.counterpartVendor,
    required this.item,
    required this.qty,
    required this.value,
    required this.status,
    required this.date,
  });
}

class Cheque {
  final String number;
  final String bank;
  final String customer;
  final double amount;
  final DateTime date;
  final ChequeStatus status;

  const Cheque({
    required this.number,
    required this.bank,
    required this.customer,
    required this.amount,
    required this.date,
    required this.status,
  });
}

/// A single line on a bill (snapshot of values at billing time).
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
}
