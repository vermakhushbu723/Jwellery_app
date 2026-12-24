import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Staff Accounts & Roles — vendor view (PRD §18).
class StaffRolesScreen extends StatelessWidget {
  const StaffRolesScreen({super.key});

  static const _staff = [
    ('Rakesh Soni', 'Owner', AppColors.burgundy),
    ('Anita Soni', 'Manager', AppColors.darkGreen),
    ('Vikram', 'Cashier', AppColors.gold),
    ('Suresh', 'Stock Staff', AppColors.amber),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Staff & Roles',
      subtitle: 'Staff accounts, role-based permissions and activity logs.',
      icon: Icons.badge_rounded,
      primaryAction: 'Add Staff',
      capabilities: const [
        'Vendor Owner: full access to business, billing, reports, staff',
        'Manager: inventory, orders, customers, reports (no ownership change)',
        'Cashier: create bills and record payments; limited reports',
        'Stock Staff: stock inward/outward, barcode, counts',
        'Activity logs for every staff action',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final s in _staff)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: s.$3.withValues(alpha: 0.15),
                  child: Icon(Icons.person, color: s.$3),
                ),
                title: Text(
                  s.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(s.$2),
                trailing: const Icon(Icons.chevron_right),
              ),
          ],
        ),
      ),
    );
  }
}
