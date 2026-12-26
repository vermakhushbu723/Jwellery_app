import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'stat_card.dart';

/// A consistent scaffold for module pages: a header with icon + subtitle,
/// optional KPI stat row, a grid of capability cards (sourced from the PRD),
/// and an optional custom body.
///
/// Screens fill it with live data through `ApiView`.
class FeaturePage extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  /// Feature bullets taken from the PRD for this module.
  final List<String> capabilities;

  /// Optional KPI tiles shown above the capabilities.
  final List<Widget> stats;

  /// Optional extra body rendered below the capabilities.
  final Widget? body;

  /// Optional primary action button label.
  final String? primaryAction;
  final VoidCallback? onPrimary;

  const FeaturePage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.accent = AppColors.burgundy,
    this.capabilities = const [],
    this.stats = const [],
    this.body,
    this.primaryAction,
    this.onPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              if (primaryAction != null)
                ElevatedButton.icon(
                  onPressed: onPrimary,
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(primaryAction!),
                ),
            ],
          ),
          const SizedBox(height: 24),
          if (stats.isNotEmpty) ...[
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 1000
                    ? 4
                    : c.maxWidth >= 640
                    ? 2
                    : 1;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.7,
                  children: stats,
                );
              },
            ),
            const SizedBox(height: 24),
          ],
          if (capabilities.isNotEmpty) ...[
            const SectionHeader('Module Capabilities'),
            LayoutBuilder(
              builder: (context, c) {
                final cols = c.maxWidth >= 1000
                    ? 3
                    : c.maxWidth >= 640
                    ? 2
                    : 1;
                return GridView.count(
                  crossAxisCount: cols,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 3.4,
                  children: [
                    for (final cap in capabilities)
                      _CapCard(text: cap, accent: accent),
                  ],
                );
              },
            ),
          ],
          if (body != null) ...[const SizedBox(height: 24), body!],
        ],
      ),
    );
  }
}

/// One row in a [RecordList].
class RecordRow {
  final IconData icon;
  final String title;
  final String subtitle;

  /// Bold text above the status pill, usually an amount.
  final String? amount;
  final Widget? status;

  /// Row menu: label -> what it does.
  final Map<String, VoidCallback> actions;
  final VoidCallback? onTap;

  const RecordRow(
    this.title,
    this.subtitle, {
    this.icon = Icons.circle,
    this.amount,
    this.status,
    this.actions = const {},
    this.onTap,
  });
}

/// A titled panel listing records from the API.
class RecordList extends StatelessWidget {
  final String title;
  final List<RecordRow> rows;
  final Color accent;
  final String emptyText;
  const RecordList({
    super.key,
    required this.title,
    required this.rows,
    this.accent = AppColors.burgundy,
    this.emptyText = 'Nothing here yet.',
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
            child: SectionHeader(title),
          ),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              child: Text(
                emptyText,
                style: const TextStyle(color: AppColors.inkSoft),
              ),
            ),
          for (final r in rows)
            ListTile(
              onTap: r.onTap,
              leading: CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                child: Icon(r.icon, color: accent, size: 20),
              ),
              title: Text(
                r.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: r.subtitle.isEmpty ? null : Text(r.subtitle),
              trailing: _trailing(r),
            ),
        ],
      ),
    );
  }

  Widget? _trailing(RecordRow r) {
    if (r.amount == null && r.status == null && r.actions.isEmpty) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (r.amount != null)
              Text(
                r.amount!,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ?r.status,
          ],
        ),
        if (r.actions.isNotEmpty)
          PopupMenuButton<VoidCallback>(
            tooltip: 'Actions for ${r.title}',
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              for (final a in r.actions.entries)
                PopupMenuItem(value: a.value, child: Text(a.key)),
            ],
          ),
      ],
    );
  }
}

class _CapCard extends StatelessWidget {
  final String text;
  final Color accent;
  const _CapCard({required this.text, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
