import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Platform Revenue Reports — admin view (PRD §16, Report table).
class RevenueReportsScreen extends StatelessWidget {
  const RevenueReportsScreen({super.key});

  static const _reports = [
    ('Subscription Revenue', Icons.card_membership_rounded),
    ('Platform Commission', Icons.percent_rounded),
    ('Advertising Income', Icons.campaign_rounded),
    ('Digital Services Income', Icons.language_rounded),
    ('Admin Revenue Summary', Icons.summarize_rounded),
    ('Refunds & Adjustments', Icons.undo_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Revenue Reports',
      subtitle: 'Subscriptions, commissions, advertising and service revenue.',
      icon: Icons.query_stats_rounded,
      accent: AppColors.darkGreen,
      stats: const [
        StatCard(
          label: 'Total Revenue (MTD)',
          value: '₹7.56 L',
          icon: Icons.account_balance_wallet_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Active Subscriptions',
          value: '312',
          icon: Icons.verified_rounded,
        ),
        StatCard(
          label: 'Expiring Soon',
          value: '27',
          icon: Icons.timelapse_rounded,
          accent: AppColors.amber,
        ),
      ],
      body: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Report Types'),
            for (final r in _reports)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(r.$2, color: AppColors.burgundy),
                title: Text(
                  r.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: const Icon(Icons.download_rounded, size: 18),
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}
