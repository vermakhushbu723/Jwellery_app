import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../data/api_client.dart';

/// Vendor Management — admin view (PRD §16).
class VendorManagementScreen extends StatelessWidget {
  const VendorManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/vendors',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Vendor Management',
          subtitle: 'All registered vendors, their type, plan and status.',
          icon: Icons.store_mall_directory_rounded,
          capabilities: const [
            'View total, verified, pending, rejected vendors',
            'Manage vendor categories and marketplace settings',
            'Product moderation and complaints handling',
            'Activate/suspend accounts with audit trail',
          ],
          body: RecordList(
            title: 'Vendors',
            rows: [
              for (final v in items)
                RecordRow(
                  v['businessName'],
                  '${v['code']} · ${v['ownerName']} · ${statusLabel(v['type'])} · ${v['city']} · ${v['plan'] ?? 'No'} plan',
                  icon: Icons.storefront,
                  status: statusPill(v['active'] ? v['kyc'] : 'suspended'),
                  actions: {
                    v['active'] ? 'Suspend account' : 'Activate account': () =>
                        page.run(
                          () => api.patch('/admin/vendors/${v['id']}/active', {
                            'active': !v['active'],
                          }),
                          done: v['active']
                              ? 'Vendor suspended.'
                              : 'Vendor activated.',
                        ),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
