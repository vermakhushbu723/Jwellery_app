import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../shell/shell_scope.dart';
import '../../theme/app_colors.dart';

/// Vendor Dashboard — white cards, Burgundy buttons, clean tables.
class VendorDashboardScreen extends StatelessWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/dashboard',
      builder: (context, data, _) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Greeting(data),
            const SizedBox(height: 20),
            _StatsGrid(data['stats']),
            const SizedBox(height: 24),
            const SectionHeader('Quick Actions'),
            const _QuickActions(),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, c) {
                final wide = c.maxWidth >= 820;
                final left = _OrdersPanel(data['orders']);
                final right = _ChequePanel(data['cheques']);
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
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  final Json data;
  const _Greeting(this.data);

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
              children: [
                Text(
                  'Namaste, ${(data['ownerName'] as String).split(' ').first} 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${data['businessName']} · ${data['plan'] == null ? 'Plan expired' : '${data['plan']} plan'} · KYC ${statusLabel(data['kyc'])}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          if (data['goldRate'] != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Gold 22K: ${Fmt.money(data['goldRate'])}/g',
                style: const TextStyle(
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
  final Json stats;
  const _StatsGrid(this.stats);

  @override
  Widget build(BuildContext context) {
    final change = stats['salesChangePct'] as int?;
    final items = [
      StatCard(
        label: "Today's Sales",
        value: Fmt.money(stats['salesToday']),
        icon: Icons.trending_up_rounded,
        accent: AppColors.darkGreen,
        sub: change == null
            ? null
            : '${change >= 0 ? '+' : ''}$change% vs yesterday',
      ),
      StatCard(
        label: 'Stock Value',
        value: Fmt.money(stats['stockValue']),
        icon: Icons.inventory_2_rounded,
      ),
      StatCard(
        label: 'Outstanding Dues',
        value: Fmt.money(stats['outstanding']),
        icon: Icons.schedule_rounded,
        accent: AppColors.mutedRed,
        sub: '${stats['dueCustomers']} customers',
      ),
      StatCard(
        label: 'Low Stock Items',
        value: '${stats['lowStock']}',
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
      ('New Bill', Icons.receipt_long_rounded, 'Billing / POS'),
      ('Add Stock', Icons.add_box_rounded, 'Inventory'),
      ('Barcode Labels', Icons.qr_code_scanner_rounded, 'Barcode'),
      ('Add Customer', Icons.person_add_alt_rounded, 'Customers'),
      ('Create Order', Icons.shopping_cart_checkout_rounded, 'Marketplace'),
      ('Update Rate', Icons.price_change_rounded, 'Daily Rate'),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final a in actions)
          _ActionChip(label: a.$1, icon: a.$2, page: a.$3),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final String page;
  const _ActionChip({
    required this.label,
    required this.icon,
    required this.page,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => ShellScope.open(context, page),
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
  final List orders;
  const _OrdersPanel(this.orders);

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Recent Vendor Orders'),
          if (orders.isEmpty) const Text('No orders yet.'),
          for (final o in orders) _OrderRow(o),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final Json o;
  const _OrderRow(this.o);

  @override
  Widget build(BuildContext context) {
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
                  '${o['item']}  ×${o['qty']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  '${o['counterpart']} · ${(o['date'] as String).asDate}',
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
                Fmt.money(o['value']),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              statusPill(o['status']),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChequePanel extends StatelessWidget {
  final List cheques;
  const _ChequePanel(this.cheques);

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Cheque Status'),
          if (cheques.isEmpty) const Text('No cheques yet.'),
          for (final c in cheques) _ChequeRow(c),
        ],
      ),
    );
  }
}

class _ChequeRow extends StatelessWidget {
  final Json c;
  const _ChequeRow(this.c);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${c['number']} · ${c['bank']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  c['customerName'],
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
                Fmt.money(c['amount']),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              statusPill(c['status']),
            ],
          ),
        ],
      ),
    );
  }
}
