import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Cheque Management (part of PRD §9).
class ChequesScreen extends StatelessWidget {
  const ChequesScreen({super.key});

  (String, Color) _status(ChequeStatus s) => switch (s) {
    ChequeStatus.cleared => ('Cleared', AppColors.darkGreen),
    ChequeStatus.bounced => ('Bounced', AppColors.mutedRed),
    ChequeStatus.received => ('Received', AppColors.amber),
    ChequeStatus.deposited => ('Deposited', AppColors.burgundy),
    ChequeStatus.cancelled => ('Cancelled', AppColors.inkSoft),
    ChequeStatus.pending => ('Pending', AppColors.amber),
  };

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Cheque Management',
      subtitle: 'Full cheque lifecycle — received is not the same as cleared.',
      icon: Icons.account_balance_wallet_rounded,
      accent: AppColors.darkGreen,
      primaryAction: 'Add Cheque',
      capabilities: const [
        'Cheque number, bank, branch, date, amount and status',
        'Status: Received, Deposited, Cleared, Bounced, Cancelled, Pending',
        'Reports distinguish received vs cleared',
        'Bounce history and re-presentation tracking',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final c in MockData.cheques)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(Icons.receipt_long, color: AppColors.burgundy),
                ),
                title: Text(
                  '#${c.number} · ${c.bank}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${c.customer} · ${Fmt.date(c.date)}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.money(c.amount),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    StatusPill(_status(c.status).$1, _status(c.status).$2),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
