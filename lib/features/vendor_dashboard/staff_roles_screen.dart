import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';

/// Staff Accounts & Roles — vendor view (PRD §18).
class StaffRolesScreen extends StatelessWidget {
  const StaffRolesScreen({super.key});

  static const _roles = {
    'manager': 'Manager',
    'cashier': 'Cashier',
    'stock': 'Stock Staff',
  };

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/staff',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Staff & Roles',
          subtitle: 'Staff accounts, role-based permissions and activity logs.',
          icon: Icons.badge_rounded,
          primaryAction: 'Add Staff',
          onPrimary: () => page.form(
            title: 'Add staff',
            note:
                'They sign in from Vendor Login with this mobile number and password.',
            fields: const [
              FormFieldSpec.text('name', 'Name'),
              FormFieldSpec.mobile('mobile', 'Mobile number'),
              FormFieldSpec.pick('role', 'Role', _roles),
              FormFieldSpec.password('password', 'Password'),
            ],
            onSubmit: (v) => api.post('/vendor/staff', v),
            done: 'Staff account created.',
          ),
          capabilities: const [
            'Vendor Owner: full access to business, billing, reports, staff',
            'Manager: inventory, orders, customers, reports (no ownership change)',
            'Cashier: create bills and record payments; limited reports',
            'Stock Staff: stock inward/outward, barcode, counts',
            'Activity logs for every staff action',
          ],
          body: RecordList(
            title: 'Staff Accounts',
            rows: [
              for (final s in items)
                RecordRow(
                  s['name'],
                  '${_roles[s['role']] ?? 'Owner'} · ${s['login']}',
                  icon: Icons.person,
                  status: statusPill(s['active'] ? 'active' : 'inactive'),
                  actions: {
                    if (s['role'] != 'owner') ...{
                      'Edit': () => page.form(
                        title: 'Edit staff',
                        fields: [
                          FormFieldSpec.text(
                            'name',
                            'Name',
                            initial: s['name'],
                          ),
                          FormFieldSpec.pick(
                            'role',
                            'Role',
                            _roles,
                            initial: s['role'],
                          ),
                        ],
                        onSubmit: (v) =>
                            api.patch('/vendor/staff/${s['id']}', v),
                        done: 'Staff updated.',
                      ),
                      s['active'] ? 'Disable login' : 'Enable login': () =>
                          page.run(
                            () => api.patch('/vendor/staff/${s['id']}', {
                              'active': !s['active'],
                            }),
                            done: 'Staff updated.',
                          ),
                    },
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
