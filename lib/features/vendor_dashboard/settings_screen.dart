import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Vendor Settings (invoice formats, tax, providers, security).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Settings',
      subtitle: 'Invoice formats, tax rules, integrations and security.',
      icon: Icons.settings_rounded,
      accent: AppColors.inkSoft,
      capabilities: [
        'Invoice format, print layout and numbering series',
        'GST defaults and rounding rules (role-controlled)',
        'Rate & making-charge dropdown configuration',
        'SMS/WhatsApp/payment-gateway provider settings',
        'Secure sessions, optional MFA, role-based access control',
        'Backups, data retention and privacy/consent settings',
      ],
      body: const DemoList(
        title: 'Configuration',
        accent: AppColors.inkSoft,
        rows: [
          DemoRow(
            'Invoice format',
            'A5 thermal · series INV-#####',
            'Configured',
            icon: Icons.receipt_long_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'GST default',
            '3% · editable by owner only',
            'On',
            icon: Icons.percent_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'WhatsApp provider',
            'Approved Business API',
            'Connected',
            icon: Icons.chat_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'SMS provider',
            'DLT-compliant (India)',
            'Connected',
            icon: Icons.sms_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Two-factor auth',
            'For owner & managers',
            'Off',
            icon: Icons.security_rounded,
            trailingColor: AppColors.amber,
          ),
        ],
      ),
    );
  }
}
