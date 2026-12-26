import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Advertising Management — admin view (PRD §13, §16).
class AdManagementScreen extends StatelessWidget {
  const AdManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/ads',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Advertising Management',
          subtitle: 'Manage ad requests, service fees and campaign statuses.',
          icon: Icons.campaign_rounded,
          accent: AppColors.gold,
          capabilities: const [
            'Manage advertising requests and service fees',
            'Track campaign statuses across Meta and Google Ads',
            'Provider integration configuration and health',
            'Managed-service workflow for vendors without direct API access',
            'Separate ad spend from platform management fee',
          ],
          body: RecordList(
            title: 'Campaign Requests',
            accent: AppColors.gold,
            emptyText: 'No campaigns yet.',
            rows: [
              for (final c in items)
                RecordRow(
                  c['name'],
                  '${c['vendor']?['businessName']} · ${c['platform']} · fee ${Fmt.money(c['fee'])}',
                  icon: Icons.campaign_rounded,
                  amount: Fmt.money(c['budget']),
                  status: statusPill(c['status']),
                  actions: {
                    'Update': () => page.form(
                      title: c['name'],
                      fields: [
                        FormFieldSpec.pick('status', 'Status', {
                          for (final s in data['statuses'] as List)
                            s as String: s,
                        }, initial: c['status']),
                        FormFieldSpec.number(
                          'spend',
                          'Spend so far (₹)',
                          initial: numText(c['spend']),
                        ),
                        FormFieldSpec.number(
                          'reach',
                          'Reach (people)',
                          initial: '${c['reach']}',
                          integer: true,
                        ),
                      ],
                      onSubmit: (v) => api.patch('/admin/ads/${c['id']}', v),
                      done: 'Campaign updated.',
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
