import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Vendor Dashboard — white cards, Burgundy buttons, clean tables.
class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Greeting(),
          const SizedBox(height: 20),
          _StatsGrid(),
          const SizedBox(height: 24),
          const SectionHeader('Quick Actions'),
          const _QuickActions(),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 820;
              final left = _OrdersPanel();
              final right = _ChequePanel();
              if (!wide) {
                return Column(
                  children: [left, const SizedBox(height: 20), right],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: left),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: right),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.burgundy, AppColors.burgundyLight],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Namaste, Rakesh 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Shree Gold Palace · Annual plan · KYC Approved',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Rate today: ₹9,700/g',
              style: TextStyle(
                color: AppColors.burgundyDark,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = const [
      StatCard(
        label: "Today's Sales",
        value: '₹2,48,500',
        icon: Icons.trending_up_rounded,
        accent: AppColors.darkGreen,
        sub: '+12% vs yesterday',
      ),
      StatCard(
        label: 'Stock Value',
        value: '₹82.4 L',
        icon: Icons.inventory_2_rounded,
        accent: AppColors.burgundy,
      ),
      StatCard(
        label: 'Outstanding Dues',
        value: '₹60,500',
        icon: Icons.schedule_rounded,
        accent: AppColors.mutedRed,
        sub: '3 customers',
      ),
      StatCard(
        label: 'Low Stock Items',
        value: '2',
        icon: Icons.warning_amber_rounded,
        accent: AppColors.amber,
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

class _QuickActions extends StatelessWidget {
  const _QuickActions();
  @override
  Widget build(BuildContext context) {
    final actions = const [
      ('New Bill', Icons.receipt_long_rounded),
      ('Add Stock', Icons.add_box_rounded),
      ('Scan Barcode', Icons.qr_code_scanner_rounded),
      ('Add Customer', Icons.person_add_alt_rounded),
      ('Create Order', Icons.shopping_cart_checkout_rounded),
      ('Update Rate', Icons.price_change_rounded),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [for (final a in actions) _ActionChip(label: a.$1, icon: a.$2)],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _ActionChip({required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: AppColors.burgundy),
              const SizedBox(width: 10),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrdersPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Recent Vendor Orders'),
          for (final o in MockData.orders) _OrderRow(o),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final VendorOrder o;
  const _OrderRow(this.o);

  (String, Color) get _status => switch (o.status) {
    OrderStatus.requested => ('Requested', AppColors.amber),
    OrderStatus.dispatched => ('Dispatched', AppColors.burgundy),
    OrderStatus.delivered => ('Delivered', AppColors.darkGreen),
    _ => (o.status.name, AppColors.inkSoft),
  };

  @override
  Widget build(BuildContext context) {
    final s = _status;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.beige,
            child: Icon(
              Icons.inventory_rounded,
              size: 18,
              color: AppColors.burgundy,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${o.item}  ×${o.qty}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  '${o.counterpartVendor} · ${Fmt.date(o.date)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(o.value),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              StatusPill(s.$1, s.$2),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChequePanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Cheque Status'),
          for (final c in MockData.cheques) _ChequeRow(c),
        ],
      ),
    );
  }
}

class _ChequeRow extends StatelessWidget {
  final Cheque c;
  const _ChequeRow(this.c);

  (String, Color) get _status => switch (c.status) {
    ChequeStatus.cleared => ('Cleared', AppColors.darkGreen),
    ChequeStatus.bounced => ('Bounced', AppColors.mutedRed),
    ChequeStatus.received => ('Received', AppColors.amber),
    _ => (c.status.name, AppColors.inkSoft),
  };

  @override
  Widget build(BuildContext context) {
    final s = _status;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${c.number} · ${c.bank}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  c.customer,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Fmt.money(c.amount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              StatusPill(s.$1, s.$2),
            ],
          ),
        ],
      ),
    );
  }
}
