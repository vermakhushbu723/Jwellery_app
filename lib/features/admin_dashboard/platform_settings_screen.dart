import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Platform Settings & Integrations — admin view (PRD §16, §19).
class PlatformSettingsScreen extends StatelessWidget {
  const PlatformSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/settings',
      builder: (context, data, page) {
        return FeaturePage(
          title: 'Platform Settings',
          subtitle: 'System settings, integrations and compliance controls.',
          icon: Icons.tune_rounded,
          accent: AppColors.inkSoft,
          capabilities: const [
            'Provider integrations: WhatsApp, SMS (DLT), payment gateway, maps',
            'Meta Ads, Google Ads, domain registrar and hosting providers',
            'Encryption in transit & at rest; payment tokenisation',
            'Backups, restore, disaster recovery and monitoring',
            'Consent, privacy notice, retention/deletion and grievance process',
            'Secure file upload validation and malware scanning',
          ],
          body: Column(
            children: [
              RecordList(
                title: 'Fees',
                accent: AppColors.inkSoft,
                rows: [
                  RecordRow(
                    'Advertising management fee',
                    'Added to the budget of every new campaign',
                    icon: Icons.campaign_rounded,
                    amount: '${numText(data['adFeePct'])}%',
                    actions: {
                      'Change': () => page.form(
                        title: 'Advertising fee',
                        fields: [
                          FormFieldSpec.number(
                            'adFeePct',
                            'Fee %',
                            initial: numText(data['adFeePct']),
                          ),
                        ],
                        onSubmit: (v) => api.patch('/admin/settings', v),
                        done: 'Fee updated.',
                      ),
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              RecordList(
                title: 'Integrations (status notes)',
                accent: AppColors.inkSoft,
                rows: [
                  for (final i in data['integrations'] as List)
                    RecordRow(
                      i['name'],
                      i['category'],
                      icon: Icons.extension_rounded,
                      status: statusPill(i['status']),
                      actions: {
                        for (final s in const [
                          'Not configured',
                          'Action needed',
                          'Connected',
                        ])
                          if (s != i['status'])
                            'Mark ${s.toLowerCase()}': () => page.run(
                              () => api.patch(
                                '/admin/settings/integrations/${i['key']}',
                                {'status': s},
                              ),
                              done: 'Status updated.',
                            ),
                      },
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
