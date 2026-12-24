import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Advertising Management — admin view (PRD §13, §16).
class AdManagementScreen extends StatelessWidget {
  const AdManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Advertising Management',
      subtitle: 'Manage ad requests, service fees and campaign statuses.',
      icon: Icons.campaign_rounded,
      accent: AppColors.gold,
      capabilities: [
        'Manage advertising requests and service fees',
        'Track campaign statuses across Meta and Google Ads',
        'Provider integration configuration and health',
        'Managed-service workflow for vendors without direct API access',
        'Separate ad spend from platform management fee',
      ],
      body: const DemoList(
        title: 'Campaign Requests',
        accent: AppColors.gold,
        rows: [
          DemoRow(
            'Festive Gold Sale',
            'Shree Gold Palace · Meta · ₹15,000',
            'Active',
            icon: Icons.campaign_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Diwali Coin Offer',
            'Shree Gold Palace · Google · ₹12,000',
            'Awaiting Approval',
            icon: Icons.hourglass_top_rounded,
            trailingColor: AppColors.amber,
          ),
          DemoRow(
            'Bridal Showcase',
            'Meena Jewellers · Meta · ₹8,000',
            'Submitted',
            icon: Icons.send_rounded,
            trailingColor: AppColors.burgundy,
          ),
          DemoRow(
            'Silver Promo',
            'Kalyan Silver House · Meta · ₹5,000',
            'Completed',
            icon: Icons.check_circle_rounded,
          ),
        ],
      ),
    );
  }
}
