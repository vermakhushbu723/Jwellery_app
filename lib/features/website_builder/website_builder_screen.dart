import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../shell/shell_scope.dart';
import '../../theme/app_colors.dart';
import 'site_model.dart';
import 'published_site_screen.dart';

/// Website Builder — a dynamic editor. All content (business name, headings,
/// featured products with prices, offer, contact, accent colour) is saved as
/// a draft; publishing makes it visible at `/site/slug`.
class WebsiteBuilderScreen extends StatefulWidget {
  const WebsiteBuilderScreen({super.key});

  @override
  State<WebsiteBuilderScreen> createState() => _WebsiteBuilderScreenState();
}

class _WebsiteBuilderScreenState extends State<WebsiteBuilderScreen> {
  SiteData? _site;
  SiteData get d => _site!;
  bool _busy = false;

  Future<void> _save(ApiViewState page, {required bool publish}) async {
    setState(() => _busy = true);
    try {
      await api.put('/vendor/website', d.toJson());
      if (publish) await api.post('/vendor/website/publish');
      page.message(
        publish ? 'Website published at ${d.publicUrl}' : 'Draft saved.',
      );
      await page.reload();
    } on ApiException catch (e) {
      page.message(e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static const _accents = [
    AppColors.gold,
    AppColors.burgundy,
    AppColors.darkGreen,
  ];

  void _refresh() => setState(() => d.touch());

  @override
  Widget build(BuildContext context) => ApiView(
    path: '/vendor/website',
    builder: (context, data, page) {
      // Loaded once: a refresh must not overwrite what is being typed.
      _site ??= SiteData.fromJson(data);
      return _editor(context, data, page);
    },
  );

  Widget _editor(BuildContext context, Json data, ApiViewState page) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + Visit button + domain
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.burgundy, AppColors.burgundyLight],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Website',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.lock,
                            size: 13,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              data['publishedAt'] == null
                                  ? 'Not published yet'
                                  : '${d.publicUrl} · published ${(data['publishedAt'] as String).asDate}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PublishedSiteScreen(data: d, preview: true),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.burgundyDark,
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Preview'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          _Group('Branding', [
            _field('Business name', d.businessName, (v) {
              d.businessName = v;
              _refresh();
            }),
            const SizedBox(height: 14),
            const Text(
              'Accent colour',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final c in _accents)
                  GestureDetector(
                    onTap: () {
                      d.accent = c;
                      _refresh();
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: d.accent == c ? AppColors.ink : AppColors.line,
                          width: d.accent == c ? 2.4 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _field('Announcement bar text', d.announcement, (v) {
              d.announcement = v;
              _refresh();
            }),
          ]),

          _Group('Hero Section', [
            _field('Eyebrow', d.heroEyebrow, (v) {
              d.heroEyebrow = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Heading', d.heroHeading, (v) {
              d.heroHeading = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Sub-heading', d.heroSub, (v) {
              d.heroSub = v;
              _refresh();
            }, lines: 3),
            const SizedBox(height: 12),
            _field('Primary button text', d.heroCta, (v) {
              d.heroCta = v;
              _refresh();
            }),
          ]),

          _Group('Featured Products', [
            for (final f in d.featured)
              _ProductEditor(
                key: ObjectKey(f),
                item: f,
                onChanged: _refresh,
                onRemove: () {
                  d.removeFeatured(f);
                  setState(() {});
                },
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => setState(() => d.addFeatured()),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Product'),
            ),
          ]),

          _Group('About Section', [
            _field('Title', d.aboutTitle, (v) {
              d.aboutTitle = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Story text', d.aboutText, (v) {
              d.aboutText = v;
              _refresh();
            }, lines: 4),
          ]),

          _Group('Offer Banner', [
            _field('Offer title', d.offerTitle, (v) {
              d.offerTitle = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Offer sub-text', d.offerSub, (v) {
              d.offerSub = v;
              _refresh();
            }),
          ]),

          _Group('Contact Details', [
            _field('Address', d.address, (v) {
              d.address = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Phone', d.phone, (v) {
              d.phone = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('WhatsApp', d.whatsapp, (v) {
              d.whatsapp = v;
              _refresh();
            }),
            const SizedBox(height: 12),
            _field('Opening hours', d.hours, (v) {
              d.hours = v;
              _refresh();
            }),
          ]),

          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: _busy ? null : () => _save(page, publish: true),
                icon: const Icon(Icons.publish_rounded, size: 18),
                label: const Text('Publish Website'),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _save(page, publish: false),
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save Draft'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShellScope.open(context, 'Domain & Hosting'),
                icon: const Icon(Icons.language_rounded, size: 18),
                label: const Text('Buy Custom Domain & Hosting'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ApiView(
            path: '/vendor/website/enquiries',
            builder: (context, data, _) => RecordList(
              title: 'Website Enquiries',
              emptyText: 'No enquiries yet.',
              rows: [
                for (final e in data['items'] as List)
                  RecordRow(
                    '${e['name']} · ${e['mobile']}',
                    '${e['message']}\n${(e['createdAt'] as String).asDateTime}',
                    icon: Icons.chat_rounded,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int lines = 1,
  }) {
    return TextFormField(
      initialValue: value,
      maxLines: lines,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: lines > 1,
      ),
      onChanged: onChanged,
    );
  }
}

/// A titled editor group card.
class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group(this.title, this.children);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [SectionHeader(title), ...children],
        ),
      ),
    );
  }
}

/// Inline editor for one featured product (name, detail, price + remove).
class _ProductEditor extends StatelessWidget {
  final FeaturedItem item;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  const _ProductEditor({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.beige.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.name,
                  decoration: const InputDecoration(
                    labelText: 'Product name',
                    isDense: true,
                  ),
                  onChanged: (v) {
                    item.name = v;
                    onChanged();
                  },
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.mutedRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.detail,
                  decoration: const InputDecoration(
                    labelText: 'Detail (metal/weight)',
                    isDense: true,
                  ),
                  onChanged: (v) {
                    item.detail = v;
                    onChanged();
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 130,
                child: TextFormField(
                  initialValue: item.price,
                  decoration: const InputDecoration(
                    labelText: 'Price',
                    isDense: true,
                  ),
                  onChanged: (v) {
                    item.price = v;
                    onChanged();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
