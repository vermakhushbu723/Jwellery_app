import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Customer CRM & Purchase History (PRD §8).
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  static List<FormFieldSpec> _fields([Customer? c]) => [
    FormFieldSpec.text('name', 'Name', initial: c?.name),
    FormFieldSpec.mobile('mobile', 'Mobile number', initial: c?.mobile),
    FormFieldSpec.text('city', 'City', initial: c?.city, required: false),
  ];

  void _statement(BuildContext context, Customer c) => showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(c.name),
      content: SizedBox(
        width: 480,
        height: 420,
        child: ApiView(
          path: '/vendor/customers/${c.id}/statement',
          builder: (context, data, _) => SingleChildScrollView(
            child: RecordList(
              title:
                  'Due ${Fmt.money(c.outstanding)} · Advance ${Fmt.money(c.advance)}',
              emptyText: 'No invoices or payments yet.',
              rows: [
                for (final e in data['entries'] as List)
                  RecordRow(
                    e['title'],
                    (e['date'] as String).asDate,
                    icon: e['kind'] == 'invoice'
                        ? Icons.receipt_long_rounded
                        : Icons.payments_rounded,
                    amount: Fmt.money(e['amount']),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/customers',
      builder: (context, data, page) {
        final customers = [
          for (final c in data['items'] as List) Customer.fromJson(c),
        ];
        final stats = data['stats'];
        return FeaturePage(
          title: 'Customers & CRM',
          subtitle:
              'Customer master, purchase history and outstanding balances.',
          icon: Icons.groups_rounded,
          primaryAction: 'Add Customer',
          onPrimary: () => page.form(
            title: 'Add customer',
            fields: _fields(),
            onSubmit: (v) => api.post('/vendor/customers', v),
            done: 'Customer added.',
          ),
          stats: [
            StatCard(
              label: 'Total Customers',
              value: '${stats['total']}',
              icon: Icons.people_alt_rounded,
            ),
            StatCard(
              label: 'Outstanding Dues',
              value: Fmt.money(stats['outstanding']),
              icon: Icons.account_balance_wallet_rounded,
              accent: AppColors.mutedRed,
            ),
            StatCard(
              label: 'Repeat Buyers',
              value: '${stats['repeatPct']}%',
              icon: Icons.favorite_rounded,
              accent: AppColors.darkGreen,
            ),
          ],
          capabilities: const [
            'Customer master: name, mobile, address, optional photo, ID, notes',
            'Purchase history across years (current, previous, older)',
            'Total purchase value, item-wise purchase, average rate',
            'Search/filter by customer, mobile, ID, date, payment status',
            'Customer statement: invoices, receipts, advances, refunds, balance',
            'Export statements subject to permissions & privacy rules',
          ],
          body: RecordList(
            title: 'Customers',
            emptyText: 'No customers yet.',
            rows: [
              for (final c in customers)
                RecordRow(
                  c.name,
                  [
                    c.code,
                    c.mobile,
                    if (c.city.isNotEmpty) c.city,
                    if (c.lastPurchase != null)
                      'Last ${Fmt.date(c.lastPurchase!)}',
                  ].join(' · '),
                  icon: Icons.person,
                  amount: Fmt.money(c.totalPurchase),
                  status: c.outstanding > 0
                      ? StatusPill(
                          'Due ${Fmt.money(c.outstanding)}',
                          AppColors.mutedRed,
                        )
                      : const StatusPill('Clear', AppColors.darkGreen),
                  onTap: () => _statement(context, c),
                  actions: {
                    'Statement': () => _statement(context, c),
                    'Edit': () => page.form(
                      title: 'Edit customer',
                      fields: _fields(c),
                      onSubmit: (v) =>
                          api.patch('/vendor/customers/${c.id}', v),
                      done: 'Customer updated.',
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
