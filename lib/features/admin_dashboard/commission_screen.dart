import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Commission & Settlements — admin view (PRD §16, §21).
class CommissionScreen extends StatelessWidget {
  const CommissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/commission',
      builder: (context, data, page) {
        final items = data['items'] as List;
        final stats = data['stats'];
        return FeaturePage(
          title: 'Commission & Settlements',
          subtitle: 'Commission rules, settlement cycles, refunds and fees.',
          icon: Icons.percent_rounded,
          accent: AppColors.darkGreen,
          primaryAction: 'Change Rate',
          onPrimary: () => page.form(
            title: 'Commission rate',
            note: 'Applies to orders delivered from now on.',
            fields: [
              FormFieldSpec.number(
                'commissionPct',
                'Commission %',
                initial: numText(data['commissionPct']),
              ),
            ],
            onSubmit: (v) => api.patch('/admin/commission/rule', v),
            done: 'Commission updated.',
          ),
          stats: [
            StatCard(
              label: 'Commission (MTD)',
              value: Fmt.money(stats['commission']),
              icon: Icons.savings_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Pending Settlement',
              value: Fmt.money(stats['pending']),
              icon: Icons.schedule_send_rounded,
              accent: AppColors.amber,
            ),
            StatCard(
              label: 'Refunds (MTD)',
              value: Fmt.money(stats['refunds']),
              icon: Icons.undo_rounded,
              accent: AppColors.mutedRed,
            ),
          ],
          capabilities: const [
            'Configure commission rules (percentage, fixed, category/order-based)',
            'Settlement cycles and payouts to vendors',
            'Refunds and platform fees',
            'Commission base clearly defined and shown to admin & vendor',
          ],
          body: RecordList(
            title:
                'Settlements · current rate ${numText(data['commissionPct'])}%',
            accent: AppColors.darkGreen,
            emptyText:
                'No settlements yet. They are created when vendor orders are delivered.',
            rows: [
              for (final s in items)
                RecordRow(
                  s['vendor']?['businessName'] ?? '',
                  s['type'] == 'refund'
                      ? 'Refund adjustment'
                      : 'GMV ${Fmt.money(s['gmv'])} · ${numText(s['pct'])}% commission',
                  icon: s['type'] == 'refund'
                      ? Icons.undo_rounded
                      : Icons.account_balance_rounded,
                  amount:
                      '${s['type'] == 'refund' ? '−' : ''}${Fmt.money(s['amount'])}',
                  status: statusPill(s['status']),
                  actions: {
                    if (s['status'] == 'pending')
                      'Mark settled': () => page.run(
                        () => api.post('/admin/commission/${s['id']}/settle'),
                        done: 'Settlement closed.',
                      ),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
