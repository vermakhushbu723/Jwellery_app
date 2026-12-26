import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/pickers.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Cheque Management (part of PRD §9).
class ChequesScreen extends StatelessWidget {
  const ChequesScreen({super.key});

  Future<void> _add(ApiViewState page) async {
    final Map<String, String> customers;
    try {
      customers = await customerOptions();
    } on ApiException catch (e) {
      return page.message(e.message);
    }
    if (customers.isEmpty) return page.message('Add a customer first.');
    if (!page.mounted) return;
    await page.form(
      title: 'Add cheque',
      note: 'Customer dues are reduced only when the cheque is cleared.',
      fields: [
        FormFieldSpec.pick('customerId', 'Customer', customers),
        const FormFieldSpec.text('number', 'Cheque number (6 digits)'),
        const FormFieldSpec.text('bank', 'Bank'),
        const FormFieldSpec.text('branch', 'Branch', required: false),
        const FormFieldSpec.number('amount', 'Amount (₹)'),
        const FormFieldSpec.date('date', 'Cheque date'),
      ],
      onSubmit: (v) => api.post('/vendor/cheques', v),
      done: 'Cheque added.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/cheques',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Cheque Management',
          subtitle:
              'Full cheque lifecycle — received is not the same as cleared.',
          icon: Icons.account_balance_wallet_rounded,
          accent: AppColors.darkGreen,
          primaryAction: 'Add Cheque',
          onPrimary: () => _add(page),
          capabilities: const [
            'Cheque number, bank, branch, date, amount and status',
            'Status: Received, Deposited, Cleared, Bounced, Cancelled, Pending',
            'Reports distinguish received vs cleared',
            'Bounce history and re-presentation tracking',
          ],
          body: RecordList(
            title: 'Cheques',
            emptyText: 'No cheques yet.',
            rows: [
              for (final c in items)
                RecordRow(
                  '#${c['number']} · ${c['bank']}',
                  '${c['customerName']} · ${(c['date'] as String).asDate}',
                  icon: Icons.receipt_long,
                  amount: Fmt.money(c['amount']),
                  status: statusPill(c['status']),
                  actions: {
                    for (final s in c['next'] as List)
                      'Mark ${statusLabel(s).toLowerCase()}': () => page.run(
                        () => api.patch('/vendor/cheques/${c['id']}/status', {
                          'status': s,
                        }),
                        done: 'Cheque marked $s.',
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
