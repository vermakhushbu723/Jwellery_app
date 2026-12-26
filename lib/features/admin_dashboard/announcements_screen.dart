import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Announcements — admin view (PRD §16).
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/announcements',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Announcements',
          subtitle: 'Broadcast updates, offers and policy changes to vendors.',
          icon: Icons.campaign_outlined,
          accent: AppColors.gold,
          primaryAction: 'New Announcement',
          onPrimary: () => page.form(
            title: 'New announcement',
            note: 'Sent immediately as an in-app notification.',
            fields: const [
              FormFieldSpec.text('title', 'Title'),
              FormFieldSpec.text('body', 'Message', lines: 4),
              FormFieldSpec.pick('audience', 'Send to', {
                'All vendors': 'All vendors',
                'wholesaler': 'Wholesalers',
                'retailer': 'Retailers',
                'individual': 'Individuals',
              }),
            ],
            submitLabel: 'Send',
            onSubmit: (v) => api.post('/admin/announcements', v),
            done: 'Announcement sent.',
          ),
          capabilities: const [
            'Create platform-wide or targeted announcements',
            'Schedule and publish updates, offers and policy changes',
            'Deliver via in-app, SMS and WhatsApp where configured',
            'Track read/delivery status',
          ],
          body: RecordList(
            title: 'Sent Announcements',
            accent: AppColors.gold,
            emptyText: 'No announcements sent yet.',
            rows: [
              for (final a in items)
                RecordRow(
                  a['title'],
                  '${statusLabel(a['audience'])} · ${(a['sentAt'] as String).asDateTime}',
                  icon: Icons.campaign_rounded,
                  status: StatusPill(
                    'Sent to ${a['recipients']}',
                    AppColors.darkGreen,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
