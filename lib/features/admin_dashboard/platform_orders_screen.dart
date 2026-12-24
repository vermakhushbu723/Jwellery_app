import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Platform Orders & GMV — admin view (PRD §16).
class PlatformOrdersScreen extends StatelessWidget {
  const PlatformOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Orders & GMV',
      subtitle: 'Platform-wide orders, GMV, cancellations and disputes.',
      icon: Icons.insights_rounded,
      stats: [
        StatCard(
          label: 'GMV (MTD)',
          value: '₹1.24 Cr',
          icon: Icons.trending_up_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Orders',
          value: '842',
          icon: Icons.receipt_long_rounded,
        ),
        StatCard(
          label: 'Cancellations',
          value: '19',
          icon: Icons.cancel_rounded,
          accent: AppColors.mutedRed,
        ),
        StatCard(
          label: 'Open Disputes',
          value: '4',
          icon: Icons.gavel_rounded,
          accent: AppColors.amber,
        ),
      ],
      capabilities: [
        'View orders, GMV, cancellations and disputes',
        'Monitor vendor activity across the platform',
        'Drill into order value, commission and settlement',
      ],
      body: const DemoList(
        title: 'Recent Platform Orders',
        rows: [
          DemoRow(
            'OR-9001 · Rope Gold Chain ×2',
            'Meena Jewellers → Shree Gold Palace · ₹3,49,200',
            'Requested',
            icon: Icons.shopping_cart_rounded,
            trailingColor: AppColors.amber,
          ),
          DemoRow(
            'OR-9002 · Silver Jhumka ×10',
            'Kalyan Silver House · ₹21,400',
            'Dispatched',
            icon: Icons.local_shipping_rounded,
            trailingColor: AppColors.burgundy,
          ),
          DemoRow(
            'OR-9003 · Diamond Ring ×5',
            'Anmol Designs · ₹1,84,300',
            'Delivered',
            icon: Icons.check_circle_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'OR-8994 · Gold Coin ×20',
            'Royal Chains Co. · ₹1,94,000',
            'Disputed',
            icon: Icons.gavel_rounded,
            trailingColor: AppColors.mutedRed,
          ),
        ],
      ),
    );
  }
}
