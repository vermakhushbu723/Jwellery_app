import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Platform Orders & GMV — admin view (PRD §16).
class PlatformOrdersScreen extends StatelessWidget {
  const PlatformOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/orders',
      builder: (context, data, page) {
        final items = data['items'] as List;
        final stats = data['stats'];
        return FeaturePage(
          title: 'Orders & GMV',
          subtitle: 'Platform-wide orders, GMV, cancellations and disputes.',
          icon: Icons.insights_rounded,
          stats: [
            StatCard(
              label: 'GMV (MTD)',
              value: Fmt.money(stats['gmv']),
              icon: Icons.trending_up_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Orders (MTD)',
              value: '${stats['orders']}',
              icon: Icons.receipt_long_rounded,
            ),
            StatCard(
              label: 'Cancellations',
              value: '${stats['cancellations']}',
              icon: Icons.cancel_rounded,
              accent: AppColors.mutedRed,
            ),
            StatCard(
              label: 'Open Disputes',
              value: '${stats['disputes']}',
              icon: Icons.gavel_rounded,
              accent: AppColors.amber,
            ),
          ],
          capabilities: const [
            'View orders, GMV, cancellations and disputes',
            'Monitor vendor activity across the platform',
            'Drill into order value, commission and settlement',
          ],
          body: Column(
            children: [
              RecordList(
                title: 'Vendor-to-Vendor Orders',
                emptyText: 'No orders yet.',
                rows: [
                  for (final o in items)
                    RecordRow(
                      '${o['code']} · ${o['item']} ×${o['qty']}',
                      '${o['buyer']} → ${o['seller']}${o['disputed'] ? '\nDispute: ${o['disputeNote']}' : ''}',
                      icon: Icons.shopping_cart_rounded,
                      amount: Fmt.money(o['value']),
                      status: statusPill(
                        o['disputed'] ? 'disputed' : o['status'],
                      ),
                      actions: {
                        if (o['disputed'])
                          'Mark dispute resolved': () => page.run(
                            () => api.post(
                              '/admin/orders/${o['id']}/resolve-dispute',
                            ),
                            done: 'Dispute resolved.',
                          ),
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              RecordList(
                title: 'Online Shop Orders',
                emptyText: 'No online orders yet.',
                rows: [
                  for (final o in data['shopItems'] as List)
                    RecordRow(
                      '${o['code']} · ${o['items']}',
                      '${(o['date'] as String).asDate} · ${o['paymentMethod']}',
                      icon: Icons.shopping_bag_rounded,
                      amount: Fmt.money(o['total']),
                      status: statusPill((o['statuses'] as List).first),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
