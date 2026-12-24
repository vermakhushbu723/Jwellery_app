import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Payments, Dues & Advances (PRD §9).
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Payments, Dues & Advances',
      subtitle: 'Record payments, track dues, advances, refunds and receipts.',
      icon: Icons.payments_rounded,
      accent: AppColors.darkGreen,
      primaryAction: 'Record Payment',
      stats: [
        StatCard(
          label: 'Collected Today',
          value: '₹1,92,000',
          icon: Icons.south_west_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Outstanding Dues',
          value: '₹60,500',
          icon: Icons.schedule_rounded,
          accent: AppColors.mutedRed,
        ),
        StatCard(
          label: 'Advances Held',
          value: '₹35,000',
          icon: Icons.savings_rounded,
          accent: AppColors.burgundy,
        ),
      ],
      capabilities: [
        'Modes: Cash, UPI/QR/gateway/bank transfer, card, cheque, mixed',
        'Amount, date/time, mode, reference number and receiving user',
        'Advance payment against order/customer, adjusted at final invoice',
        'Partial payment, outstanding due, due date, reminders, receipts',
        'Refunds, reversals, adjustments with reason & audit trail',
        'Payment receipt / due reminder via SMS/WhatsApp',
      ],
      body: const DemoList(
        title: 'Recent Payments',
        accent: AppColors.darkGreen,
        rows: [
          DemoRow(
            'Sunita Agarwal',
            'UPI · 14 Dec 2026 · INV-20481',
            '₹50,000',
            icon: Icons.south_west_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Deepak Malhotra',
            'Cash · 12 Dec 2026 · INV-20466',
            '₹30,000',
            icon: Icons.payments_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Fatima Sheikh',
            'Advance · 10 Dec 2026 · OR-9001',
            '₹35,000',
            icon: Icons.savings_rounded,
            trailingColor: AppColors.burgundy,
          ),
          DemoRow(
            'Ramesh Traders',
            'Due · pending · INV-20450',
            '₹12,500',
            icon: Icons.schedule_rounded,
            trailingColor: AppColors.mutedRed,
          ),
        ],
      ),
    );
  }
}
