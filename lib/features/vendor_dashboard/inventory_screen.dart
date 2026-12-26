import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';
import 'product_forms.dart';

/// Inventory & Stock Management (PRD §6).
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  void _move(ApiViewState page, Product p) => page.form(
    title: 'Stock movement — ${p.sku}',
    note: '${p.quantity} in hand, ${p.reserved} reserved for orders.',
    fields: const [
      FormFieldSpec.pick('type', 'Type', {
        'purchase': 'Purchase (in)',
        'return': 'Customer return (in)',
        'damage': 'Damage (out)',
        'adjustment': 'Adjustment (+ or −)',
      }),
      FormFieldSpec.number('qty', 'Quantity', integer: true),
      FormFieldSpec.text('note', 'Note', required: false),
    ],
    onSubmit: (v) => api.post('/vendor/inventory/${p.id}/movements', v),
    done: 'Stock updated.',
  );

  void _ledger(BuildContext context, Product p) => showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('Stock register — ${p.sku}'),
      content: SizedBox(
        width: 480,
        height: 420,
        child: ApiView(
          path: '/vendor/inventory/${p.id}/movements',
          builder: (context, data, _) => SingleChildScrollView(
            child: RecordList(
              title: p.name,
              emptyText: 'No movements yet.',
              rows: [
                for (final m in data['items'] as List)
                  RecordRow(
                    statusLabel(m['type']),
                    [
                      (m['createdAt'] as String).asDateTime,
                      ?m['note'],
                      ?m['by'],
                    ].join(' · '),
                    icon: Icons.swap_vert_rounded,
                    amount: '${m['qty'] > 0 ? '+' : ''}${m['qty']}',
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/inventory',
      builder: (context, data, page) {
        final products = [
          for (final p in data['items'] as List) Product.fromJson(p),
        ];
        final stats = data['stats'];
        return FeaturePage(
          title: 'Inventory & Stock',
          subtitle:
              'Traceable stock ledger with movements, valuation and audit.',
          icon: Icons.inventory_2_rounded,
          primaryAction: 'Add Stock Item',
          onPrimary: () => addProduct(page),
          stats: [
            StatCard(
              label: 'Stock Items',
              value: '${stats['items']}',
              icon: Icons.category_rounded,
            ),
            StatCard(
              label: 'Stock Value',
              value: Fmt.money(stats['value']),
              icon: Icons.account_balance_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Low Stock',
              value: '${stats['low']}',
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
          body: RecordList(
            title: 'Stock Items',
            emptyText: 'No stock yet. Add your first item.',
            rows: [
              for (final p in products)
                RecordRow(
                  p.name,
                  '${p.sku} · ${p.metal} · Gross ${Fmt.gm(p.grossWeight)} / Net ${Fmt.gm(p.netWeight)}',
                  icon: Icons.diamond_outlined,
                  status: p.available <= 0
                      ? const StatusPill('Out of stock', AppColors.mutedRed)
                      : StatusPill(
                          '${p.available} avail',
                          p.lowStock ? AppColors.amber : AppColors.darkGreen,
                        ),
                  onTap: () => _ledger(context, p),
                  actions: {
                    'Stock in / out': () => _move(page, p),
                    'Stock register': () => _ledger(context, p),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
