import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'widgets/stat_card.dart';

/// 'partiallyFulfilled' -> 'Partially fulfilled'
String statusLabel(String s) {
  if (s.isEmpty) return s;
  final words = s.replaceAllMapped(
    RegExp(r'(?<=[a-z])([A-Z])'),
    (m) => ' ${m[1]!.toLowerCase()}',
  );
  return words[0].toUpperCase() + words.substring(1);
}

/// One colour language for every status in the app.
Color statusColor(String s) => switch (s.toLowerCase()) {
  'approved' ||
  'active' ||
  'accepted' ||
  'delivered' ||
  'cleared' ||
  'paid' ||
  'settled' ||
  'printed' ||
  'connected' ||
  'resolved' ||
  'completed' => AppColors.darkGreen,
  'rejected' ||
  'bounced' ||
  'disputed' ||
  'suspended' ||
  'expired' ||
  'blocked' => AppColors.mutedRed,
  'cancelled' ||
  'closed' ||
  'inactive' ||
  'draft' ||
  'not configured' => AppColors.inkSoft,
  'dispatched' ||
  'deposited' ||
  'ready' ||
  'in progress' ||
  'submitted' ||
  'confirmed' => AppColors.burgundy,
  _ => AppColors.amber,
};

StatusPill statusPill(String s) => StatusPill(statusLabel(s), statusColor(s));
