import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Subscription & Plan Management — vendor view (PRD §3).
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  static const _plans = [
    ('Monthly', '1 month', '₹999'),
    ('Quarterly', '3 months', '₹2,699'),
    ('Half-Yearly', '6 months', '₹4,999'),
    ('Annual', '12 months', '₹8,999'),
    ('Lifetime', 'Lifetime', '₹49,999'),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Subscription & Plan',
      subtitle: 'Your current plan, renewals and available upgrades.',
      icon: Icons.card_membership_rounded,
      accent: AppColors.gold,
      stats: const [
        StatCard(
          label: 'Current Plan',
          value: 'Annual',
          icon: Icons.verified_rounded,
          accent: AppColors.darkGreen,
          sub: 'Renews 14 May 2027',
        ),
        StatCard(
          label: 'Staff Seats',
          value: '5 / 10',
          icon: Icons.people_rounded,
        ),
        StatCard(
          label: 'Storage Used',
          value: '2.1 / 20 GB',
          icon: Icons.cloud_rounded,
          accent: AppColors.burgundy,
        ),
      ],
      capabilities: const [
        'Online payment, confirmation, invoice/receipt, transaction history',
        'Auto-renewal with consent & mandate, else manual renewal',
        'Expiry alerts, grace period, upgrade/downgrade, cancellation',
        'Plan-wise limits: users, stock, invoices, branches, storage, reports',
      ],
      body: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Available Plans'),
            for (final p in _plans)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.gold,
                ),
                title: Text(
                  p.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(p.$2),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      p.$3,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.burgundy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Choose'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
