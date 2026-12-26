import 'package:flutter/material.dart';

import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';

/// Roles & Permissions — admin view (PRD §18, §16).
class RolesPermissionsScreen extends StatelessWidget {
  const RolesPermissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/roles',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Roles & Permissions',
          subtitle: 'Role-based access control across the platform.',
          icon: Icons.admin_panel_settings_rounded,
          capabilities: const [
            'Manage roles and granular permissions',
            'Role-based access control and vendor-level data isolation',
            'Strong authentication and optional MFA for admins',
          ],
          body: RecordList(
            title: 'Roles',
            rows: [
              for (final r in items)
                RecordRow(
                  r['name'],
                  [
                    r['description'],
                    if ((r['modules'] as List).isNotEmpty)
                      'Can edit: ${[for (final m in r['modules'] as List)
                        if (m['write']) m['module']].join(', ')}',
                  ].join('\n'),
                  icon: Icons.shield_rounded,
                  amount: '${r['users']} user${r['users'] == 1 ? '' : 's'}',
                ),
            ],
          ),
        );
      },
    );
  }
}
