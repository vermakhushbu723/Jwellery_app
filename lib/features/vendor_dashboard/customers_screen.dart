import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../theme/app_colors.dart';

/// Customer CRM & Purchase History (PRD §8).
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final totalDue = MockData.customers.fold<double>(
      0,
      (s, c) => s + c.outstanding,
    );
    return FeaturePage(
      title: 'Customers & CRM',
      subtitle: 'Customer master, purchase history and outstanding balances.',
      icon: Icons.groups_rounded,
      primaryAction: 'Add Customer',
      stats: [
        StatCard(
          label: 'Total Customers',
          value: '${MockData.customers.length}',
          icon: Icons.people_alt_rounded,
        ),
        StatCard(
          label: 'Outstanding Dues',
          value: Fmt.money(totalDue),
          icon: Icons.account_balance_wallet_rounded,
          accent: AppColors.mutedRed,
        ),
        const StatCard(
          label: 'Repeat Buyers',
          value: '68%',
          icon: Icons.favorite_rounded,
          accent: AppColors.darkGreen,
        ),
      ],
      capabilities: const [
        'Customer master: name, mobile, address, optional photo, ID, notes',
        'Purchase history across years (current, previous, older)',
        'Total purchase value, item-wise purchase, average rate',
        'Search/filter by customer, mobile, ID, date, payment status',
        'Customer statement: invoices, receipts, advances, refunds, balance',
        'Export statements subject to permissions & privacy rules',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final c in MockData.customers)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(Icons.person, color: AppColors.burgundy),
                ),
                title: Text(
                  c.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${c.id} · ${c.mobile} · ${c.city} · Last ${Fmt.date(c.lastPurchase)}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.money(c.totalPurchase),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    c.outstanding > 0
                        ? StatusPill(
                            'Due ${Fmt.money(c.outstanding)}',
                            AppColors.mutedRed,
                          )
                        : const StatusPill('Clear', AppColors.darkGreen),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
