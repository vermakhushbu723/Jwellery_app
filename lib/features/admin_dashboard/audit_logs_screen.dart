import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Audit Logs — admin view (PRD §16, §19).
class AuditLogsScreen extends StatelessWidget {
  const AuditLogsScreen({super.key});

  static const _logs = [
    ('KYC approved — VN-1003', 'admin@platform · 14 Dec 2026 11:04'),
    ('Commission rule updated to 2.5%', 'admin@platform · 13 Dec 2026 18:22'),
    ('Plan "Annual" price changed', 'admin@platform · 12 Dec 2026 09:40'),
    ('Vendor VN-1005 suspended', 'admin@platform · 10 Dec 2026 15:11'),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Audit Logs',
      subtitle: 'Immutable record of sensitive admin and financial actions.',
      icon: Icons.history_rounded,
      accent: AppColors.inkSoft,
      capabilities: const [
        'Logs for invoices, stock edits, rate changes, payments, cheque status',
        'Admin actions, account changes and financial adjustments',
        'Reviewer, timestamp and before/after values',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final l in _logs)
              ListTile(
                leading: const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.burgundy,
                ),
                title: Text(
                  l.$1,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(l.$2),
              ),
          ],
        ),
      ),
    );
  }
}
