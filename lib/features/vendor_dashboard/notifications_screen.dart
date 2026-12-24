import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Notifications & Communication (PRD §15).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _items = [
    (
      'Order OR-9001 received',
      'Meena Jewellers requested 2× Rope Gold Chain',
      Icons.shopping_cart_rounded,
      AppColors.amber,
    ),
    (
      'Cheque #004512 due for deposit',
      'HDFC Bank · ₹50,000 · Sunita Agarwal',
      Icons.receipt_long_rounded,
      AppColors.burgundy,
    ),
    (
      'Subscription renews soon',
      'Annual plan renews on 14 May 2027',
      Icons.card_membership_rounded,
      AppColors.darkGreen,
    ),
    (
      'Payment received',
      '₹30,000 via UPI from Deepak Malhotra',
      Icons.payments_rounded,
      AppColors.darkGreen,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Notifications',
      subtitle: 'In-app, SMS and WhatsApp alerts across your business.',
      icon: Icons.notifications_rounded,
      capabilities: const [
        'WhatsApp via approved Business Platform provider & templates',
        'SMS via authorised DLT-compliant provider (India)',
        'Store delivery status and provider reference IDs',
        'Events: KYC, connections, orders, invoices, payments, subscription',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final n in _items)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: n.$4.withValues(alpha: 0.15),
                  child: Icon(n.$3, color: n.$4, size: 20),
                ),
                title: Text(
                  n.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(n.$2),
              ),
          ],
        ),
      ),
    );
  }
}
