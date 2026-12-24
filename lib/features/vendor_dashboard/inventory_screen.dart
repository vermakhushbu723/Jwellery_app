import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Inventory & Stock Management (PRD §6).
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final low = MockData.products.where((p) => p.lowStock).length;
    return FeaturePage(
      title: 'Inventory & Stock',
      subtitle: 'Traceable stock ledger with movements, valuation and audit.',
      icon: Icons.inventory_2_rounded,
      primaryAction: 'Add Stock Item',
      stats: [
        StatCard(
          label: 'Stock Items',
          value: '${MockData.products.length}',
          icon: Icons.category_rounded,
        ),
        const StatCard(
          label: 'Stock Value',
          value: '₹82.4 L',
          icon: Icons.account_balance_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Low Stock',
          value: '$low',
          icon: Icons.warning_amber_rounded,
          accent: AppColors.amber,
        ),
      ],
      capabilities: const [
        'Create/edit stock item, upload images, unique SKU/barcode',
        'Opening, purchase inward, sales outward, returns, damage, adjustment',
        'Track quantity, pieces, gross weight, net weight',
        'Available, reserved, sold and low-stock quantities',
        'Stock register with date-wise movement & user audit history',
        'Branch/location-wise stock (multi-branch)',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final p in MockData.products)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(
                    Icons.diamond_outlined,
                    color: AppColors.burgundy,
                  ),
                ),
                title: Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${p.sku} · ${p.metal} · Gross ${Fmt.gm(p.grossWeight)} / Net ${Fmt.gm(p.netWeight)}',
                ),
                trailing: p.status == StockStatus.outOfStock
                    ? const StatusPill('Out of stock', AppColors.mutedRed)
                    : StatusPill(
                        '${p.available} avail',
                        p.lowStock ? AppColors.amber : AppColors.darkGreen,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
