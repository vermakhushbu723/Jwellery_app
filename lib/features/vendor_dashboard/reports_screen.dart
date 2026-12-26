import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/report_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Accounting & Financial Reports (PRD §10).
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _reports = [
    ('Daily Sales Report', Icons.today_rounded, 'daily-sales'),
    ('Purchase Report', Icons.shopping_bag_rounded, 'purchases'),
    ('Cash & Bank Book', Icons.account_balance_rounded, 'cash-bank'),
    (
      'Customer Outstanding',
      Icons.person_search_rounded,
      'customer-outstanding',
    ),
    ('Vendor Payables', Icons.request_quote_rounded, 'vendor-payables'),
    ('Stock Report', Icons.inventory_rounded, 'stock'),
    ('Profit / Margin Report', Icons.trending_up_rounded, 'margin'),
    ('Cheque Report', Icons.receipt_long_rounded, 'cheques'),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Reports & Accounts',
      subtitle:
          'Operational financial reports, filterable by date, year, branch & mode.',
      icon: Icons.bar_chart_rounded,
      accent: AppColors.darkGreen,
      capabilities: const [
        'Opening & closing balances with controlled adjustments',
        'Filter by date range, financial year, vendor, branch, payment mode',
        'Full audit trail on posted transactions',
        'Note: statutory balance sheet needs a full accounting ledger (scoped separately)',
      ],
      body: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Available Reports'),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 700 ? 2 : 1;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 5,
                  children: [
                    for (final r in _reports)
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.line),
                        ),
                        leading: Icon(r.$2, color: AppColors.burgundy),
                        title: Text(
                          r.$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.open_in_new_rounded,
                          size: 18,
                        ),
                        onTap: () =>
                            showReport(context, '/vendor/reports/${r.$3}'),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
