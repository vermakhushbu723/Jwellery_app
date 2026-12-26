import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Audit Logs — admin view (PRD §16, §19).
class AuditLogsScreen extends StatelessWidget {
  const AuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/audit-logs',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Audit Logs',
          subtitle:
              'Immutable record of sensitive admin and financial actions.',
          icon: Icons.history_rounded,
          accent: AppColors.inkSoft,
          capabilities: const [
            'Logs for invoices, stock edits, rate changes, payments, cheque status',
            'Admin actions, account changes and financial adjustments',
            'Reviewer, timestamp and before/after values',
          ],
          body: RecordList(
            title: 'Latest Actions',
            emptyText: 'No actions logged yet.',
            rows: [
              for (final l in items)
                RecordRow(
                  l['action'],
                  [
                    '${l['actor']} (${l['role'] ?? '—'})',
                    if (l['vendor'] != null) l['vendor']['businessName'],
                    (l['createdAt'] as String).asDateTime,
                  ].join(' · '),
                  icon: Icons.verified_user_outlined,
                ),
            ],
          ),
        );
      },
    );
  }
}
