import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Business Profile, KYC & Verification — vendor view (PRD §2).
class BusinessProfileScreen extends StatelessWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/profile',
      builder: (context, data, page) {
        return FeaturePage(
          title: 'Business Profile & KYC',
          subtitle: 'Your verification status and uploaded documents.',
          icon: Icons.verified_user_rounded,
          accent: AppColors.darkGreen,
          primaryAction: 'Edit Profile',
          onPrimary: () => page.form(
            title: 'Edit business profile',
            fields: [
              FormFieldSpec.text(
                'businessName',
                'Business name',
                initial: data['businessName'],
              ),
              FormFieldSpec.text(
                'ownerName',
                'Owner name',
                initial: data['ownerName'],
              ),
              FormFieldSpec.pick('type', 'Business type', const {
                'wholesaler': 'Wholesaler',
                'retailer': 'Retailer',
                'individual': 'Individual',
              }, initial: data['type']),
              FormFieldSpec.text(
                'email',
                'Email',
                initial: data['email'],
                required: false,
              ),
              FormFieldSpec.text(
                'address',
                'Address',
                initial: data['address'],
                required: false,
                lines: 2,
              ),
              FormFieldSpec.text('city', 'City', initial: data['city']),
              FormFieldSpec.text('state', 'State', initial: data['state']),
              FormFieldSpec.text(
                'pin',
                'PIN code',
                initial: data['pin'],
                required: false,
              ),
            ],
            onSubmit: (v) => api.patch('/vendor/profile', v),
            done: 'Profile updated.',
          ),
          stats: [
            StatCard(
              label: 'KYC Status',
              value: statusLabel(data['kyc']),
              icon: Icons.verified_user_rounded,
              accent: statusColor(data['kyc']),
              sub: (data['kycNote'] ?? '') == '' ? null : data['kycNote'],
            ),
            StatCard(
              label: 'Business Type',
              value: statusLabel(data['type']),
              icon: Icons.storefront_rounded,
            ),
            StatCard(
              label: 'Vendor ID',
              value: data['code'],
              icon: Icons.tag_rounded,
              accent: AppColors.burgundy,
            ),
          ],
          capabilities: const [
            'Mobile OTP verification; optional alternate mobile',
            'Business name, owner, email, type, address, city, state, PIN, GPS',
            'Documents encrypted, private and access-controlled',
            'Admin review: Pending, Approved, Rejected, More Info Required',
            'Consent, audit logs and retention/deletion rules',
          ],
          body: RecordList(
            title: 'Document Checklist',
            accent: AppColors.darkGreen,
            rows: [
              for (final d in data['documents'] as List)
                RecordRow(
                  d['name'],
                  '',
                  icon: d['submitted']
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  status: StatusPill(
                    d['submitted'] ? 'Submitted' : 'Not submitted',
                    d['submitted'] ? AppColors.darkGreen : AppColors.inkSoft,
                  ),
                  actions: {
                    if (data['kyc'] != 'approved')
                      d['submitted']
                          ? 'Mark not submitted'
                          : 'Mark submitted': () => page.run(
                        () => api.patch(
                          '/vendor/profile/documents/${d['key']}',
                          {'submitted': !d['submitted']},
                        ),
                        done: 'Checklist updated.',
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
