import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Daily Rate & Making Charge Management (PRD §12).
class DailyRateScreen extends StatelessWidget {
  const DailyRateScreen({super.key});

  static num _change(Json r) =>
      r['oldRate'] == null ? 0 : (r['rate'] as num) - (r['oldRate'] as num);

  static IconData _icon(Json r) => switch (_change(r)) {
    > 0 => Icons.trending_up_rounded,
    < 0 => Icons.trending_down_rounded,
    _ => Icons.price_change_rounded,
  };

  static Color _color(Json r) => switch (_change(r)) {
    > 0 => AppColors.darkGreen,
    < 0 => AppColors.mutedRed,
    _ => AppColors.gold,
  };

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/rates',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Daily Rate & Making Charge',
          subtitle: 'Update metal rates and making charges with full history.',
          icon: Icons.price_change_rounded,
          accent: AppColors.gold,
          primaryAction: 'Update Rate',
          onPrimary: () => page.form(
            title: 'Update metal rate',
            note:
                'All stock items of this metal are repriced. Saved invoices do not change.',
            fields: [
              FormFieldSpec.pick('metal', 'Metal', {
                for (final m in {
                  'Gold 22K',
                  'Gold 24K',
                  'Gold 18K',
                  'Silver 925',
                  'Platinum',
                  for (final r in items) r['metal'] as String,
                })
                  m: m,
              }),
              const FormFieldSpec.number('rate', 'New rate per gram (₹)'),
            ],
            onSubmit: (v) => api.post('/vendor/rates', v),
            done: 'Rate updated.',
          ),
          capabilities: const [
            'Update metal/item rate and making charges anytime',
            'Rate history: effective date/time, old value, new value, updated-by',
            'Making charge by percentage, fixed, per gram or per piece',
            'Category-wise and item-wise defaults with override permissions',
            'Saved invoices preserve exact rate/charges at billing time',
          ],
          body: RecordList(
            title: 'Rate History',
            accent: AppColors.gold,
            emptyText: 'No rates yet. Update a rate to start.',
            rows: [
              for (final r in items)
                RecordRow(
                  r['metal'],
                  '${(r['effectiveAt'] as String).asDateTime} · by ${r['by'] ?? '—'}',
                  icon: _icon(r),
                  status: StatusPill('${Fmt.money2(r['rate'])}/g', _color(r)),
                ),
            ],
          ),
        );
      },
    );
  }
}
