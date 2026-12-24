import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../theme/app_colors.dart';

/// Daily Rate & Making Charge Management (PRD §12).
class DailyRateScreen extends StatelessWidget {
  const DailyRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Daily Rate & Making Charge',
      subtitle: 'Update metal rates and making charges with full history.',
      icon: Icons.price_change_rounded,
      accent: AppColors.gold,
      primaryAction: 'Update Rate',
      capabilities: [
        'Update metal/item rate and making charges anytime',
        'Rate history: effective date/time, old value, new value, updated-by',
        'Making charge by percentage, fixed, per gram or per piece',
        'Category-wise and item-wise defaults with override permissions',
        'Saved invoices preserve exact rate/charges at billing time',
      ],
      body: const DemoList(
        title: 'Rate History',
        accent: AppColors.gold,
        rows: [
          DemoRow(
            'Gold 22K',
            '14 Dec 2026 10:02 · by Rakesh',
            '₹9,700/g',
            icon: Icons.trending_up_rounded,
            trailingColor: AppColors.darkGreen,
          ),
          DemoRow(
            'Gold 22K',
            '13 Dec 2026 09:45 · by Rakesh',
            '₹9,640/g',
            icon: Icons.price_change_rounded,
          ),
          DemoRow(
            'Silver 925',
            '14 Dec 2026 10:03 · by Anita',
            '₹92/g',
            icon: Icons.trending_down_rounded,
            trailingColor: AppColors.mutedRed,
          ),
          DemoRow(
            'Gold 18K',
            '14 Dec 2026 10:05 · by Rakesh',
            '₹7,940/g',
            icon: Icons.price_change_rounded,
          ),
        ],
      ),
    );
  }
}
