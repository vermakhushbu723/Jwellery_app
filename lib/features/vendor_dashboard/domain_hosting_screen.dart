import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';

/// Domain, Hosting & Digital Services (PRD §14.2).
class DomainHostingScreen extends StatelessWidget {
  const DomainHostingScreen({super.key});

  static const _icons = {
    'Domain': Icons.language_rounded,
    'Hosting': Icons.dns_rounded,
    'SSL': Icons.lock_rounded,
    'Email': Icons.email_rounded,
    'Website': Icons.web_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/services',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Domain & Hosting',
          subtitle: 'Buy domains, hosting, SSL and other digital services.',
          icon: Icons.dns_rounded,
          primaryAction: 'Request Service',
          onPrimary: () => page.form(
            title: 'Request a service',
            note:
                'Our team will confirm availability and price before activating it.',
            fields: [
              FormFieldSpec.pick('kind', 'Service', {
                for (final k in _icons.keys) k: k,
              }),
              const FormFieldSpec.text('name', 'Domain name / details'),
            ],
            submitLabel: 'Send request',
            onSubmit: (v) => api.post('/vendor/services', v),
            done: 'Request sent.',
          ),
          capabilities: const [
            'Search, register, renew and manage DNS via approved registrar',
            'Hosting plans: storage/bandwidth, backups, SSL, renewal reminders',
            'Transparent provider, plan, renewal date, price, taxes & support',
            'Website deployment, migration and technical support (paid)',
            'Integration catalogue for other third-party services',
            'Secure records: orders, provisioning, credentials handover, renewals',
          ],
          body: RecordList(
            title: 'Your Services',
            emptyText: 'No services requested yet.',
            rows: [
              for (final s in items)
                RecordRow(
                  s['name'],
                  [
                    s['kind'],
                    if (s['price'] > 0) Fmt.money(s['price']),
                    if (s['renewsAt'] != null)
                      'renews ${(s['renewsAt'] as String).asDate}',
                  ].join(' · '),
                  icon: _icons[s['kind']] ?? Icons.dns_rounded,
                  status: statusPill(s['status']),
                ),
            ],
          ),
        );
      },
    );
  }
}
