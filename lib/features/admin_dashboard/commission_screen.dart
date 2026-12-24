import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Commission & Settlements — admin view (PRD §16, §21).
class CommissionScreen extends StatelessWidget {
  const CommissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Commission & Settlements',
      subtitle: 'Commission rules, settlement cycles, refunds and fees.',
      icon: Icons.percent_rounded,
      accent: AppColors.darkGreen,
      stats: [
        StatCard(
          label: 'Commission (MTD)',
          value: '₹1,85,500',
          icon: Icons.savings_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Pending Settlement',
          value: '₹42,000',
          icon: Icons.schedule_send_rounded,
          accent: AppColors.amber,
        ),
        StatCard(
          label: 'Refunds (MTD)',
          value: '₹8,500',
          icon: Icons.undo_rounded,
          accent: AppColors.mutedRed,
        ),
      ],
      capabilities: [
        'Configure commission rules (percentage, fixed, category/order-based)',
        'Settlement cycles and payouts to vendors',
        'Refunds and platform fees',
        'Commission base clearly defined and shown to admin & vendor',
      ],
      body: const DemoList(
        title: 'Recent Settlements',
        accent: AppColors.darkGreen,
        rows: [
          DemoRow(
            'Shree Gold Palace',
            'GMV ₹8,40,000 · 2.5% commission',
            '₹21,000',
            icon: Icons.account_balance_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Kalyan Silver House',
            'GMV ₹2,14,000 · 2.5%',
            '₹5,350',
            icon: Icons.account_balance_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Anmol Designs',
            'GMV ₹1,84,300 · 2.5%',
            'Pending',
            icon: Icons.schedule_send_rounded,
            trailingColor: AppColors.amber,
          ),
          DemoRow(
            'Royal Chains Co.',
            'Refund adjustment',
            '-₹8,500',
            icon: Icons.undo_rounded,
            trailingColor: AppColors.mutedRed,
          ),
        ],
      ),
    );
  }
}
