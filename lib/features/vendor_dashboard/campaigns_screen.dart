import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Advertising Campaign Management (PRD §13).
class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Advertising Campaigns',
      subtitle: 'Promote your shop on Instagram, Facebook and YouTube.',
      icon: Icons.campaign_rounded,
      accent: AppColors.gold,
      primaryAction: 'New Campaign',
      stats: [
        StatCard(
          label: 'Active Campaigns',
          value: '2',
          icon: Icons.play_circle_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Total Reach',
          value: '48.2K',
          icon: Icons.visibility_rounded,
        ),
        StatCard(
          label: 'Spend (MTD)',
          value: '₹24,000',
          icon: Icons.currency_rupee_rounded,
          accent: AppColors.burgundy,
        ),
      ],
      capabilities: [
        'Select Instagram/Facebook (Meta) and YouTube (Google Ads)',
        'Objective, target audience, location, duration, budget, creatives',
        'Ad spend shown separately from platform service/management fee',
        'Vendor approves creative, targeting & budget before launch',
        'Status: Draft, Awaiting Approval, Submitted, Active, Paused, etc.',
        'Metrics: spend, reach, impressions, clicks, leads (where available)',
        'Managed-campaign fallback where direct API access is unavailable',
      ],
      body: const DemoList(
        title: 'Your Campaigns',
        accent: AppColors.gold,
        rows: [
          DemoRow(
            'Festive Gold Sale',
            'Instagram + Facebook · ₹15,000 budget',
            'Active',
            icon: Icons.campaign_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Bridal Collection Reel',
            'Instagram · ₹9,000 budget',
            'Active',
            icon: Icons.play_circle_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Diwali Coin Offer',
            'YouTube · ₹12,000 budget',
            'Awaiting Approval',
            icon: Icons.hourglass_top_rounded,
            trailingColor: AppColors.amber,
          ),
          DemoRow(
            'Silver Jhumka Promo',
            'Facebook · ₹5,000 budget',
            'Completed',
            icon: Icons.check_circle_rounded,
          ),
        ],
      ),
    );
  }
}
