import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Platform Settings & Integrations — admin view (PRD §16, §19).
class PlatformSettingsScreen extends StatelessWidget {
  const PlatformSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Platform Settings',
      subtitle: 'System settings, integrations and compliance controls.',
      icon: Icons.tune_rounded,
      accent: AppColors.inkSoft,
      capabilities: [
        'Provider integrations: WhatsApp, SMS (DLT), payment gateway, maps',
        'Meta Ads, Google Ads, domain registrar and hosting providers',
        'Encryption in transit & at rest; payment tokenisation',
        'Backups, restore, disaster recovery and monitoring',
        'Consent, privacy notice, retention/deletion and grievance process',
        'Secure file upload validation and malware scanning',
      ],
      body: const DemoList(
        title: 'Integrations',
        accent: AppColors.inkSoft,
        rows: [
          DemoRow(
            'Razorpay',
            'Payment gateway',
            'Connected',
            icon: Icons.payment_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'WhatsApp Business API',
            'Messaging',
            'Connected',
            icon: Icons.chat_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'DLT SMS Provider',
            'Messaging (India)',
            'Connected',
            icon: Icons.sms_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Meta Ads',
            'Advertising',
            'Connected',
            icon: Icons.campaign_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Google Ads',
            'Advertising',
            'Action needed',
            icon: Icons.warning_amber_rounded,
            trailingColor: AppColors.amber,
          ),
          DemoRow(
            'GoDaddy Reseller',
            'Domain registrar',
            'Connected',
            icon: Icons.dns_rounded,
            trailingColor: AppColors.darkGreen,
          ),
        ],
      ),
    );
  }
}
