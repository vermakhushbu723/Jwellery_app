import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Subscription Plan Management — admin view (PRD §3, §16).
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Subscription Plans',
      subtitle: 'Create plans, coupons, trials, renewals and entitlements.',
      icon: Icons.sell_rounded,
      accent: AppColors.gold,
      primaryAction: 'Create Plan',
      capabilities: [
        'Create/edit/disable plans and set promotional pricing',
        'Configure prices, taxes, feature limits, validity, trials, renewals',
        'Plan-wise controls: users, stock, invoices, branches, storage, reports',
        'Coupons, trials and renewal rules',
        'View active and expired subscriptions',
        'Define lifetime-plan inclusions and exclusions',
      ],
      body: const DemoList(
        title: 'Active Plans',
        accent: AppColors.gold,
        rows: [
          DemoRow(
            'Monthly',
            '₹999 · 1 month · 142 subscribers',
            'Live',
            icon: Icons.card_membership_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Quarterly',
            '₹2,699 · 3 months · 61 subscribers',
            'Live',
            icon: Icons.card_membership_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Annual',
            '₹8,999 · 12 months · 94 subscribers',
            'Live',
            icon: Icons.card_membership_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Lifetime',
            '₹49,999 · one-time · 15 subscribers',
            'Live',
            icon: Icons.workspace_premium_rounded,
            trailingColor: AppColors.darkGreen,
          ),
        ],
      ),
    );
  }
}
