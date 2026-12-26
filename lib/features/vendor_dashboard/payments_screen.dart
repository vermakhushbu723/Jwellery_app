import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/pickers.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Payments, Dues & Advances (PRD §9).
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  static const _icons = {
    'payment': Icons.south_west_rounded,
    'advance': Icons.savings_rounded,
    'refund': Icons.undo_rounded,
  };

  Future<void> _record(ApiViewState page) async {
    final Map<String, String> customers;
    try {
      customers = await customerOptions();
    } on ApiException catch (e) {
      return page.message(e.message);
    }
    if (customers.isEmpty) return page.message('Add a customer first.');
    if (!page.mounted) return;
    await page.form(
      title: 'Record payment',
      note:
          'A payment clears the oldest dues first; any extra is kept as advance.',
      fields: [
        FormFieldSpec.pick('customerId', 'Customer', customers),
        const FormFieldSpec.pick('type', 'Type', {
          'payment': 'Payment against dues',
          'advance': 'Advance',
          'refund': 'Refund of advance',
        }),
        const FormFieldSpec.number('amount', 'Amount (₹)'),
        const FormFieldSpec.pick('mode', 'Mode', {
          'Cash': 'Cash',
          'UPI': 'UPI',
          'Card': 'Card',
          'Bank Transfer': 'Bank Transfer',
        }),
        const FormFieldSpec.text('reference', 'Reference no.', required: false),
      ],
      onSubmit: (v) => api.post('/vendor/payments', v),
      done: 'Payment recorded.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/payments',
      builder: (context, data, page) {
        final items = data['items'] as List;
        final stats = data['stats'];
        return FeaturePage(
          title: 'Payments, Dues & Advances',
          subtitle:
              'Record payments, track dues, advances, refunds and receipts.',
          icon: Icons.payments_rounded,
          accent: AppColors.darkGreen,
          primaryAction: 'Record Payment',
          onPrimary: () => _record(page),
          stats: [
            StatCard(
              label: 'Collected Today',
              value: Fmt.money(stats['collectedToday']),
              icon: Icons.south_west_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Outstanding Dues',
              value: Fmt.money(stats['outstanding']),
              icon: Icons.schedule_rounded,
              accent: AppColors.mutedRed,
            ),
            StatCard(
              label: 'Advances Held',
              value: Fmt.money(stats['advances']),
              icon: Icons.savings_rounded,
              accent: AppColors.burgundy,
            ),
          ],
          capabilities: const [
            'Modes: Cash, UPI/QR/gateway/bank transfer, card, cheque, mixed',
            'Amount, date/time, mode, reference number and receiving user',
            'Advance payment against order/customer, adjusted at final invoice',
            'Partial payment, outstanding due, due date, reminders, receipts',
            'Refunds, reversals, adjustments with reason & audit trail',
            'Payment receipt / due reminder via SMS/WhatsApp',
          ],
          body: RecordList(
            title: 'Recent Payments',
            accent: AppColors.darkGreen,
            emptyText: 'No payments recorded yet.',
            rows: [
              for (final p in items)
                RecordRow(
                  p['customerName'],
                  [
                    '${p['mode']}',
                    (p['date'] as String).asDate,
                    if (p['reference'] != null) p['reference'],
                  ].join(' · '),
                  icon: _icons[p['type']] ?? Icons.payments_rounded,
                  amount:
                      '${p['type'] == 'refund' ? '−' : ''}${Fmt.money(p['amount'])}',
                  status: StatusPill(
                    statusLabel(p['type']),
                    p['type'] == 'refund'
                        ? AppColors.mutedRed
                        : AppColors.darkGreen,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
