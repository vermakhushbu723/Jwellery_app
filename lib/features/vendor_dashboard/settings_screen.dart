import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../data/session_store.dart';
import '../../theme/app_colors.dart';

/// Vendor Settings (invoice formats, tax, providers, security).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/settings',
      builder: (context, data, page) {
        return FeaturePage(
          title: 'Settings',
          subtitle: 'Invoice formats, tax rules, integrations and security.',
          icon: Icons.settings_rounded,
          accent: AppColors.inkSoft,
          primaryAction: 'Get Support',
          onPrimary: () => page.form(
            title: 'Raise a support ticket',
            fields: const [
              FormFieldSpec.text('subject', 'Subject'),
              FormFieldSpec.text('message', 'Describe the problem', lines: 4),
            ],
            submitLabel: 'Send',
            onSubmit: (v) => api.post('/vendor/support', v),
            done: 'Ticket raised. Track it below.',
          ),
          capabilities: const [
            'Invoice format, print layout and numbering series',
            'GST defaults and rounding rules (role-controlled)',
            'Rate & making-charge dropdown configuration',
            'SMS/WhatsApp/payment-gateway provider settings',
            'Secure sessions, optional MFA, role-based access control',
            'Backups, data retention and privacy/consent settings',
          ],
          body: Column(
            children: [
              RecordList(
                title: 'Configuration',
                accent: AppColors.inkSoft,
                rows: [
                  RecordRow(
                    'Invoice format',
                    '${data['invoiceFormat']} · series ${data['invoicePrefix']}#####',
                    icon: Icons.receipt_long_rounded,
                    actions: {
                      'Change': () => page.form(
                        title: 'Invoice format',
                        fields: [
                          FormFieldSpec.pick('invoiceFormat', 'Paper', const {
                            'A4': 'A4',
                            'A5': 'A5',
                            'Thermal': 'Thermal',
                          }, initial: data['invoiceFormat']),
                          FormFieldSpec.text(
                            'invoicePrefix',
                            'Number prefix',
                            initial: data['invoicePrefix'],
                          ),
                        ],
                        onSubmit: (v) => api.patch('/vendor/settings', v),
                        done: 'Settings saved.',
                      ),
                    },
                  ),
                  RecordRow(
                    'GST default',
                    '${numText(data['gstPct'])}% · editable by owner only',
                    icon: Icons.percent_rounded,
                    actions: {
                      'Change': () => page.form(
                        title: 'GST default',
                        fields: [
                          FormFieldSpec.number(
                            'gstPct',
                            'GST %',
                            initial: numText(data['gstPct']),
                          ),
                        ],
                        onSubmit: (v) => api.patch('/vendor/settings', v),
                        done: 'Settings saved.',
                      ),
                    },
                  ),
                  const RecordRow(
                    'WhatsApp provider',
                    'Needs a Business API account',
                    icon: Icons.chat_rounded,
                    status: StatusPill('Not configured', AppColors.inkSoft),
                  ),
                  const RecordRow(
                    'SMS provider',
                    'Needs a DLT-registered provider',
                    icon: Icons.sms_rounded,
                    status: StatusPill('Not configured', AppColors.inkSoft),
                  ),
                  RecordRow(
                    'Password',
                    'Other devices are signed out after a change',
                    icon: Icons.security_rounded,
                    actions: {
                      'Change': () => page.form(
                        title: 'Change password',
                        fields: const [
                          FormFieldSpec.password(
                            'currentPassword',
                            'Current password',
                          ),
                          FormFieldSpec.password('newPassword', 'New password'),
                        ],
                        onSubmit: (v) async => SessionStore.vendor.save(
                          await api.post('/auth/change-password', v),
                        ),
                        done: 'Password changed.',
                      ),
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ApiView(
                key: ValueKey(page.revision),
                path: '/vendor/support',
                builder: (context, data, page) => RecordList(
                  title: 'Support Tickets',
                  emptyText: 'No tickets raised.',
                  rows: [
                    for (final t in data['items'] as List)
                      RecordRow(
                        t['subject'],
                        t['code'],
                        icon: Icons.support_agent_rounded,
                        status: statusPill(t['status']),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
