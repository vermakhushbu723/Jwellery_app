import 'package:flutter/material.dart';

import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Super Admin Dashboard — Ivory background, Gold highlights, clean tables.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final approved = MockData.vendors
        .where((v) => v.kyc == KycStatus.approved)
        .length;
    final pending = MockData.vendors
        .where((v) => v.kyc == KycStatus.pending || v.kyc == KycStatus.moreInfo)
        .length;
    final rejected = MockData.vendors
        .where((v) => v.kyc == KycStatus.rejected)
        .length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatsGrid(
            total: MockData.vendors.length,
            approved: approved,
            pending: pending,
            rejected: rejected,
          ),
          const SizedBox(height: 24),
          const SectionHeader('Platform Revenue (This Month)'),
          const _RevenueRow(),
          const SizedBox(height: 24),
          SectionHeader(
            'Vendor KYC Review',
            trailing: TextButton(
              onPressed: () {},
              child: const Text('View all'),
            ),
          ),
          const _VendorTable(),
        ],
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
  const _RevenueRow();
  @override
  Widget build(BuildContext context) {
    final items = const [
      ('Subscriptions', '₹4,20,000', Icons.card_membership_rounded),
      ('Commissions', '₹1,85,500', Icons.percent_rounded),
      ('Advertising', '₹96,000', Icons.campaign_rounded),
      ('Digital Services', '₹54,250', Icons.language_rounded),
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
  const _VendorTable();

  (String, Color) _kyc(KycStatus s) => switch (s) {
    KycStatus.approved => ('Approved', AppColors.darkGreen),
    KycStatus.pending => ('Pending', AppColors.amber),
    KycStatus.moreInfo => ('More Info', AppColors.amber),
    KycStatus.rejected => ('Rejected', AppColors.mutedRed),
  };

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
          for (final v in MockData.vendors) _row(context, v),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, Vendor v) {
    final k = _kyc(v.kyc);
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
                  v.businessName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${v.id} · ${v.ownerName}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(v.type.name)),
          Expanded(flex: 2, child: Text(v.city)),
          Expanded(flex: 2, child: Text(v.plan)),
          Expanded(flex: 2, child: StatusPill(k.$1, k.$2)),
          SizedBox(
            width: 96,
            child: v.kyc == KycStatus.approved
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

  void _review(BuildContext context, Vendor v) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Review KYC — ${v.businessName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _DocRow('Aadhaar document'),
            _DocRow('PAN card'),
            _DocRow('Shop photograph'),
            _DocRow('BIS licence (if applicable)'),
            SizedBox(height: 10),
            Text(
              'Documents are access-controlled and audit-logged.',
              style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('More Info'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.mutedRed),
            onPressed: () => Navigator.pop(context),
            child: const Text('Reject'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkGreen,
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }
}

class _DocRow extends StatelessWidget {
  final String name;
  const _DocRow(this.name);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            size: 18,
            color: AppColors.burgundy,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(name)),
          const Icon(Icons.lock_outline, size: 14, color: AppColors.inkSoft),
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
