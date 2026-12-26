import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';

/// Website/Domain/Hosting Service Catalogue — admin view (PRD §14, §16).
class ServiceCatalogueScreen extends StatelessWidget {
  const ServiceCatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/services',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Service Catalogue',
          subtitle:
              'Website, domain, hosting orders, renewals and provisioning.',
          icon: Icons.inventory_rounded,
          capabilities: const [
            'Manage website/domain/hosting service catalogue',
            'Orders, renewals and provisioning status',
            'Transparent provider, plan, price, taxes and support responsibility',
            'Secure credentials handover records',
            'Third-party integration catalogue (subject to provider availability)',
          ],
          body: RecordList(
            title: 'Service Orders',
            emptyText: 'No service orders yet.',
            rows: [
              for (final s in items)
                RecordRow(
                  s['name'],
                  [
                    s['vendor']?['businessName'],
                    s['kind'],
                    if (s['renewsAt'] != null)
                      'renews ${(s['renewsAt'] as String).asDate}',
                  ].join(' · '),
                  icon: Icons.dns_rounded,
                  amount: Fmt.money(s['price']),
                  status: statusPill(s['status']),
                  actions: {
                    'Update': () => page.form(
                      title: s['name'],
                      fields: [
                        FormFieldSpec.pick('status', 'Status', {
                          for (final x in data['statuses'] as List)
                            x as String: x,
                        }, initial: s['status']),
                        FormFieldSpec.number(
                          'price',
                          'Price (₹)',
                          initial: numText(s['price']),
                        ),
                        const FormFieldSpec.date(
                          'renewsAt',
                          'Renewal date',
                          required: false,
                        ),
                      ],
                      onSubmit: (v) =>
                          api.patch('/admin/services/${s['id']}', v),
                      done: 'Service updated.',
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
