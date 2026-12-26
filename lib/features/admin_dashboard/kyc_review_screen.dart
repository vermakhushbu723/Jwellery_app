import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';
import 'kyc_actions.dart';

/// KYC Document Review — admin view (PRD §16).
class KycReviewScreen extends StatelessWidget {
  const KycReviewScreen({super.key});

  static String _submitted(Json v) {
    final names = [
      for (final d in v['documents'] as List)
        if (d['submitted']) d['name'],
    ];
    return names.isEmpty ? 'nothing yet' : names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/kyc',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'KYC Review',
          subtitle: 'Review documents with restricted access and audit trail.',
          icon: Icons.fact_check_rounded,
          accent: AppColors.amber,
          capabilities: const [
            'Restricted access to sensitive Aadhaar/PAN documents',
            'Mark Pending, Approved, Rejected or More Information Required',
            'Review audit trail (reviewer, timestamp, decision)',
            'Notify vendor via in-app/SMS/WhatsApp',
          ],
          body: RecordList(
            title: 'Waiting for Review',
            accent: AppColors.amber,
            emptyText: 'No applications pending review 🎉',
            rows: [
              for (final v in items)
                RecordRow(
                  v['businessName'],
                  '${v['code']} · ${v['ownerName']} · ${v['city']}\nSubmitted: ${_submitted(v)}',
                  icon: Icons.description_outlined,
                  status: statusPill(v['kyc']),
                  actions: {
                    'Approve': () => reviewKyc(page, v, 'approved'),
                    'Ask for more info': () => reviewKyc(page, v, 'moreInfo'),
                    'Reject': () => reviewKyc(page, v, 'rejected'),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
