import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/report_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Platform Revenue Reports — admin view (PRD §16, Report table).
class RevenueReportsScreen extends StatelessWidget {
  const RevenueReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/revenue',
      builder: (context, data, page) {
        final stats = data['stats'];
        return FeaturePage(
          title: 'Revenue Reports',
          subtitle:
              'Subscriptions, commissions, advertising and service revenue.',
          icon: Icons.query_stats_rounded,
          accent: AppColors.darkGreen,
          stats: [
            StatCard(
              label: 'Total Revenue (MTD)',
              value: Fmt.money(stats['total']),
              icon: Icons.account_balance_wallet_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Active Subscriptions',
              value: '${stats['activeSubscriptions']}',
              icon: Icons.verified_rounded,
            ),
            StatCard(
              label: 'Expiring in 30 days',
              value: '${stats['expiringSoon']}',
              icon: Icons.timelapse_rounded,
              accent: AppColors.amber,
            ),
          ],
          body: RecordList(
            title: 'Report Types',
            accent: AppColors.darkGreen,
            rows: [
              for (final r in data['reports'] as List)
                RecordRow(
                  r['title'],
                  '',
                  icon: Icons.summarize_rounded,
                  onTap: () =>
                      showReport(context, '/admin/revenue/${r['key']}'),
                ),
            ],
          ),
        );
      },
    );
  }
}
