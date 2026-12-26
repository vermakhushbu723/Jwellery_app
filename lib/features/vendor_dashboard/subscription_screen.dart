import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Subscription & Plan Management — vendor view (PRD §3).
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  Future<void> _choose(BuildContext context, ApiViewState page, Json p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Switch to ${p['name']}?'),
        content: Text(
          'It starts today and replaces your current plan, including any days '
          'left. ${Fmt.money(p['price'])} is payable; our team confirms the '
          'payment, as online payment is not available yet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Switch plan'),
          ),
        ],
      ),
    );
    if (ok != true || !page.mounted) return;
    await page.run(
      () => api.post('/vendor/subscription', {'planId': p['id']}),
      done: '${p['name']} plan is active.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/subscription',
      builder: (context, data, page) {
        final Json? current = data['current'];
        return FeaturePage(
          title: 'Subscription & Plan',
          subtitle: 'Your current plan, renewals and available upgrades.',
          icon: Icons.card_membership_rounded,
          accent: AppColors.gold,
          stats: [
            StatCard(
              label: 'Current Plan',
              value: current?['planName'] ?? 'Expired',
              icon: Icons.verified_rounded,
              accent: current == null
                  ? AppColors.mutedRed
                  : AppColors.darkGreen,
              sub: current == null
                  ? 'Choose a plan to continue'
                  : current['endsAt'] == null
                  ? 'Lifetime'
                  : 'Valid till ${(current['endsAt'] as String).asDate}',
            ),
            StatCard(
              label: 'Active Logins',
              value: '${data['staff']}',
              icon: Icons.people_rounded,
            ),
            StatCard(
              label: 'Payment',
              value: current == null
                  ? '—'
                  : statusLabel(current['paymentStatus']),
              icon: Icons.payments_rounded,
              accent: statusColor(current?['paymentStatus'] ?? ''),
            ),
          ],
          capabilities: const [
            'Online payment, confirmation, invoice/receipt, transaction history',
            'Auto-renewal with consent & mandate, else manual renewal',
            'Expiry alerts, grace period, upgrade/downgrade, cancellation',
            'Plan-wise limits: users, stock, invoices, branches, storage, reports',
          ],
          body: RecordList(
            title: 'Available Plans',
            accent: AppColors.gold,
            rows: [
              for (final p in data['plans'] as List)
                RecordRow(
                  p['name'],
                  p['months'] == 0
                      ? 'Lifetime'
                      : '${p['months']} month${p['months'] == 1 ? '' : 's'}',
                  icon: Icons.workspace_premium_rounded,
                  amount: Fmt.money(p['price']),
                  status: current?['plan'] == p['id']
                      ? statusPill('active')
                      : null,
                  actions: {'Choose': () => _choose(context, page, p)},
                ),
            ],
          ),
        );
      },
    );
  }
}
