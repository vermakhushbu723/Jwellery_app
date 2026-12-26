import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Advertising Campaign Management (PRD §13).
class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

  void _set(ApiViewState page, Json c, String status) => page.run(
    () => api.patch('/vendor/campaigns/${c['id']}/status', {'status': status}),
    done: 'Campaign updated.',
  );

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/campaigns',
      builder: (context, data, page) {
        final items = data['items'] as List;
        final stats = data['stats'];
        return FeaturePage(
          title: 'Advertising Campaigns',
          subtitle: 'Promote your shop on Instagram, Facebook and YouTube.',
          icon: Icons.campaign_rounded,
          accent: AppColors.gold,
          primaryAction: 'New Campaign',
          onPrimary: () => page.form(
            title: 'New campaign',
            note: 'The platform team reviews it before launch.',
            fields: const [
              FormFieldSpec.text('name', 'Campaign name'),
              FormFieldSpec.pick('platform', 'Platform', {
                'Instagram': 'Instagram',
                'Facebook': 'Facebook',
                'Instagram + Facebook': 'Instagram + Facebook',
                'YouTube': 'YouTube',
              }),
              FormFieldSpec.text(
                'objective',
                'Objective / audience',
                required: false,
              ),
              FormFieldSpec.number('budget', 'Budget (₹)'),
            ],
            submitLabel: 'Submit',
            onSubmit: (v) => api.post('/vendor/campaigns', v),
            done: 'Campaign sent for approval.',
          ),
          stats: [
            StatCard(
              label: 'Active Campaigns',
              value: '${stats['active']}',
              icon: Icons.play_circle_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Total Reach',
              value: '${stats['reach']}',
              icon: Icons.visibility_rounded,
            ),
            StatCard(
              label: 'Spend (MTD)',
              value: Fmt.money(stats['spend']),
              icon: Icons.currency_rupee_rounded,
              accent: AppColors.burgundy,
            ),
          ],
          capabilities: const [
            'Select Instagram/Facebook (Meta) and YouTube (Google Ads)',
            'Objective, target audience, location, duration, budget, creatives',
            'Ad spend shown separately from platform service/management fee',
            'Vendor approves creative, targeting & budget before launch',
            'Status: Draft, Awaiting Approval, Submitted, Active, Paused, etc.',
            'Metrics: spend, reach, impressions, clicks, leads (where available)',
            'Managed-campaign fallback where direct API access is unavailable',
          ],
          body: RecordList(
            title: 'Your Campaigns',
            accent: AppColors.gold,
            emptyText: 'No campaigns yet.',
            rows: [
              for (final c in items)
                RecordRow(
                  c['name'],
                  '${c['platform']} · ${Fmt.money(c['budget'])} budget + ${Fmt.money(c['fee'])} fee',
                  icon: Icons.campaign_rounded,
                  status: statusPill(c['status']),
                  actions: {
                    if (c['status'] == 'Active')
                      'Pause': () => _set(page, c, 'Paused'),
                    if (c['status'] == 'Paused')
                      'Resume': () => _set(page, c, 'Active'),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
