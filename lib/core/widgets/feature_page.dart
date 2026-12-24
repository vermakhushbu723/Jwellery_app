import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'stat_card.dart';

/// A consistent scaffold for module pages: a header with icon + subtitle,
/// optional KPI stat row, a grid of capability cards (sourced from the PRD),
/// and an optional custom body.
///
/// This keeps every menu item backed by a real, informative page so the
/// full platform scope is visible even before each module is wired to APIs.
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
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('$primaryAction (demo)')),
                  ),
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

/// One demo row in a [DemoList].
class DemoRow {
  final IconData icon;
  final String title;
  final String subtitle;
  final String trailing;
  final Color? trailingColor;
  const DemoRow(
    this.title,
    this.subtitle,
    this.trailing, {
    this.icon = Icons.circle,
    this.trailingColor,
  });
}

/// A titled panel listing demo rows — a quick way to give any module page
/// representative sample data.
class DemoList extends StatelessWidget {
  final String title;
  final List<DemoRow> rows;
  final Color accent;
  const DemoList({
    super.key,
    required this.title,
    required this.rows,
    this.accent = AppColors.burgundy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
            child: SectionHeader(title),
          ),
          for (final r in rows)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: accent.withValues(alpha: 0.12),
                child: Icon(r.icon, color: accent, size: 20),
              ),
              title: Text(
                r.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: r.subtitle.isEmpty ? null : Text(r.subtitle),
              trailing: r.trailing.isEmpty
                  ? null
                  : StatusPill(r.trailing, r.trailingColor ?? accent),
            ),
        ],
      ),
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
