import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../shell/shell_scope.dart';
import '../../theme/app_colors.dart';
import 'kyc_actions.dart';

/// Super Admin Dashboard — Ivory background, Gold highlights, clean tables.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/dashboard',
      builder: (context, data, page) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatsGrid(
              total: data['stats']['total'],
              approved: data['stats']['approved'],
              pending: data['stats']['pending'],
              rejected: data['stats']['rejected'],
            ),
            const SizedBox(height: 24),
            const SectionHeader('Platform Revenue (This Month)'),
            _RevenueRow(data['revenue']),
            const SizedBox(height: 24),
            SectionHeader(
              'Vendor KYC Review',
              trailing: TextButton(
                onPressed: () => ShellScope.open(context, 'KYC Review'),
                child: const Text('View all'),
              ),
            ),
            _VendorTable(data['vendors'], page),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final int total, approved, pending, rejected;
  const _StatsGrid({
    required this.total,
    required this.approved,
    required this.pending,
    required this.rejected,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      StatCard(
        label: 'Total Vendors',
        value: '$total',
        icon: Icons.store_rounded,
        accent: AppColors.burgundy,
      ),
      StatCard(
        label: 'Verified',
        value: '$approved',
        icon: Icons.verified_rounded,
        accent: AppColors.darkGreen,
      ),
      StatCard(
        label: 'Pending Review',
        value: '$pending',
        icon: Icons.pending_actions_rounded,
        accent: AppColors.amber,
      ),
      StatCard(
        label: 'Rejected',
        value: '$rejected',
        icon: Icons.block_rounded,
        accent: AppColors.mutedRed,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 1000
            ? 4
            : c.maxWidth >= 640
            ? 2
            : 1;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.7,
          children: items,
        );
      },
    );
  }
}

class _RevenueRow extends StatelessWidget {
  final Json revenue;
  const _RevenueRow(this.revenue);
  @override
  Widget build(BuildContext context) {
    final items = [
      (
        'Subscriptions',
        Fmt.money(revenue['subscriptions']),
        Icons.card_membership_rounded,
      ),
      ('Commissions', Fmt.money(revenue['commissions']), Icons.percent_rounded),
      (
        'Advertising',
        Fmt.money(revenue['advertising']),
        Icons.campaign_rounded,
      ),
      (
        'Digital Services',
        Fmt.money(revenue['services']),
        Icons.language_rounded,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 4 : 2;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: cols == 4 ? 2.6 : 2.0,
          children: [
            for (final i in items)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.goldSoft),
                ),
                child: Row(
                  children: [
                    Icon(i.$3, color: AppColors.gold, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            i.$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _VendorTable extends StatelessWidget {
  final List vendors;
  final ApiViewState page;
  const _VendorTable(this.vendors, this.page);

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: const [
                Expanded(flex: 3, child: _Head('Business')),
                Expanded(flex: 2, child: _Head('Type')),
                Expanded(flex: 2, child: _Head('City')),
                Expanded(flex: 2, child: _Head('Plan')),
                Expanded(flex: 2, child: _Head('KYC')),
                SizedBox(width: 96, child: _Head('Action')),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final v in vendors) _row(context, v),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Json v) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v['businessName'],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${v['code']} · ${v['ownerName']}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(statusLabel(v['type']))),
          Expanded(flex: 2, child: Text(v['city'])),
          Expanded(flex: 2, child: Text(v['plan'] ?? '—')),
          Expanded(flex: 2, child: statusPill(v['kyc'])),
          SizedBox(
            width: 96,
            child: v['kyc'] == 'approved'
                ? const Icon(
                    Icons.verified,
                    color: AppColors.darkGreen,
                    size: 20,
                  )
                : TextButton(
                    onPressed: () => _review(context, v),
                    child: const Text('Review'),
                  ),
          ),
        ],
      ),
    );
  }

  void _review(BuildContext context, Json v) {
    void decide(BuildContext dialog, String status) {
      Navigator.pop(dialog);
      reviewKyc(page, v, status);
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Review KYC — ${v['businessName']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final d in v['documents'] as List)
              _DocRow(d['name'], d['submitted']),
            const SizedBox(height: 10),
            const Text(
              'Ticked documents are marked submitted by the vendor. Your decision is audit-logged.',
              style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => decide(context, 'moreInfo'),
            child: const Text('More Info'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.mutedRed),
            onPressed: () => decide(context, 'rejected'),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkGreen,
            ),
            onPressed: () => decide(context, 'approved'),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }
}

class _DocRow extends StatelessWidget {
  final String name;
  final bool submitted;
  const _DocRow(this.name, this.submitted);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            submitted ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: submitted ? AppColors.darkGreen : AppColors.inkSoft,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(name)),
        ],
      ),
    );
  }
}

class _Head extends StatelessWidget {
  final String text;
  const _Head(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 12,
        color: AppColors.inkSoft,
      ),
    );
  }
}
