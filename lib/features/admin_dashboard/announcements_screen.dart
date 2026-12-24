import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Announcements — admin view (PRD §16).
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Announcements',
      subtitle: 'Broadcast updates, offers and policy changes to vendors.',
      icon: Icons.campaign_outlined,
      accent: AppColors.gold,
      primaryAction: 'New Announcement',
      capabilities: [
        'Create platform-wide or targeted announcements',
        'Schedule and publish updates, offers and policy changes',
        'Deliver via in-app, SMS and WhatsApp where configured',
        'Track read/delivery status',
      ],
      body: const DemoList(
        title: 'Published Announcements',
        accent: AppColors.gold,
        rows: [
          DemoRow(
            'Festive season commission update',
            'All vendors · 12 Dec 2026',
            'Sent',
            icon: Icons.campaign_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'New WhatsApp templates available',
            'All vendors · 08 Dec 2026',
            'Sent',
            icon: Icons.campaign_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Scheduled maintenance 20 Dec',
            'All vendors · scheduled',
            'Scheduled',
            icon: Icons.schedule_rounded,
            trailingColor: AppColors.amber,
          ),
        ],
      ),
    );
  }
}
