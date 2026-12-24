import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Roles & Permissions — admin view (PRD §18, §16).
class RolesPermissionsScreen extends StatelessWidget {
  const RolesPermissionsScreen({super.key});

  static const _roles = [
    ('Super Admin', 'Platform-wide admin with strong auth & audit logging'),
    (
      'Platform Support',
      'Support access only when authorised; data restricted',
    ),
    ('Vendor Owner', 'Full access to own business and settings'),
    ('Manager', 'Inventory, orders, customers, reports'),
    ('Cashier', 'Billing and payments; limited reports'),
    ('Stock Staff', 'Stock, barcode and counts only'),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Roles & Permissions',
      subtitle: 'Role-based access control across the platform.',
      icon: Icons.admin_panel_settings_rounded,
      capabilities: const [
        'Manage roles and granular permissions',
        'Role-based access control and vendor-level data isolation',
        'Strong authentication and optional MFA for admins',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final r in _roles)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(
                    Icons.shield_rounded,
                    color: AppColors.burgundy,
                    size: 20,
                  ),
                ),
                title: Text(
                  r.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(r.$2),
              ),
          ],
        ),
      ),
    );
  }
}
