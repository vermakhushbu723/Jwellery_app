import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Notifications & Communication (PRD §15).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static const _icons = {
    'order': Icons.shopping_cart_rounded,
    'cheque': Icons.receipt_long_rounded,
    'subscription': Icons.card_membership_rounded,
    'payment': Icons.payments_rounded,
    'kyc': Icons.verified_user_rounded,
    'network': Icons.hub_rounded,
    'announcement': Icons.campaign_rounded,
    'enquiry': Icons.chat_rounded,
    'service': Icons.dns_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/notifications',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Notifications',
          subtitle: 'In-app, SMS and WhatsApp alerts across your business.',
          icon: Icons.notifications_rounded,
          primaryAction: 'Mark all read',
          onPrimary: data['unread'] == 0
              ? null
              : () => page.run(
                  () => api.post('/vendor/notifications/read-all'),
                  done: 'All marked as read.',
                ),
          capabilities: const [
            'WhatsApp via approved Business Platform provider & templates',
            'SMS via authorised DLT-compliant provider (India)',
            'Store delivery status and provider reference IDs',
            'Events: KYC, connections, orders, invoices, payments, subscription',
          ],
          body: RecordList(
            title: data['unread'] == 0
                ? 'All caught up'
                : '${data['unread']} unread',
            emptyText: 'No notifications yet.',
            rows: [
              for (final n in items)
                RecordRow(
                  n['title'],
                  [
                    if (n['body'] != '') n['body'],
                    (n['createdAt'] as String).asDateTime,
                  ].join('\n'),
                  icon: _icons[n['kind']] ?? Icons.notifications_rounded,
                  status: n['read']
                      ? null
                      : const StatusPill('New', AppColors.amber),
                  onTap: n['read']
                      ? null
                      : () => page.run(
                          () => api.patch(
                            '/vendor/notifications/${n['id']}/read',
                            const {},
                          ),
                        ),
                ),
            ],
          ),
        );
      },
    );
  }
}
