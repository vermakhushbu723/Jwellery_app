import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Vendor-to-vendor Orders & Fulfilment (PRD §4.2).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  (String, Color) _status(OrderStatus s) => switch (s) {
    OrderStatus.requested => ('Requested', AppColors.amber),
    OrderStatus.accepted => ('Accepted', AppColors.burgundy),
    OrderStatus.rejected => ('Rejected', AppColors.mutedRed),
    OrderStatus.partiallyFulfilled => ('Partial', AppColors.amber),
    OrderStatus.ready => ('Ready', AppColors.burgundy),
    OrderStatus.dispatched => ('Dispatched', AppColors.burgundy),
    OrderStatus.delivered => ('Delivered', AppColors.darkGreen),
    OrderStatus.cancelled => ('Cancelled', AppColors.inkSoft),
  };

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Orders & Fulfilment',
      subtitle: 'Incoming and outgoing vendor orders with stock reservation.',
      icon: Icons.shopping_cart_checkout_rounded,
      primaryAction: 'Create Order',
      capabilities: const [
        'Enquiry, add to order, instant order request & confirmation',
        'Accept, Reject, Partially Fulfil, Ready, Dispatched, Delivered, Cancel',
        'Order history, invoice, payment status, delivery details',
        'Dispute/return notes',
        'Overselling prevented via stock reservation & atomic updates',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final o in MockData.orders)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(
                    Icons.local_shipping_rounded,
                    color: AppColors.burgundy,
                  ),
                ),
                title: Text(
                  '${o.id} · ${o.item} ×${o.qty}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${o.counterpartVendor} · ${Fmt.date(o.date)}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.money(o.value),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    StatusPill(_status(o.status).$1, _status(o.status).$2),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
