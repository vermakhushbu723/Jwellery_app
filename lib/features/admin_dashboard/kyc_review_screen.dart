import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// KYC Document Review — admin view (PRD §16).
class KycReviewScreen extends StatelessWidget {
  const KycReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pending = MockData.vendors
        .where((v) => v.kyc == KycStatus.pending || v.kyc == KycStatus.moreInfo)
        .toList();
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
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            if (pending.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No applications pending review 🎉'),
              ),
            for (final v in pending)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(
                    Icons.description_outlined,
                    color: AppColors.burgundy,
                  ),
                ),
                title: Text(
                  v.businessName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${v.id} · ${v.ownerName} · ${v.city}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(onPressed: () {}, child: const Text('Reject')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.darkGreen,
                      ),
                      onPressed: () {},
                      child: const Text('Approve'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
