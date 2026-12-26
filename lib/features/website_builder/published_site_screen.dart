import 'package:flutter/material.dart';

import '../../core/widgets/api_view.dart';
import 'site_model.dart';
import 'site_pages/site_shared.dart';
import 'site_pages/home_page.dart';
import 'site_pages/collections_page.dart';
import 'site_pages/featured_page.dart';
import 'site_pages/about_page.dart';
import 'site_pages/gallery_page.dart';
import 'site_pages/offers_page.dart';
import 'site_pages/contact_page.dart';

/// Public page of a vendor's published website (`/site/slug`).
class PublicSiteScreen extends StatelessWidget {
  final String slug;
  const PublicSiteScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ApiView(
      path: '/public/sites/${Uri.encodeComponent(slug)}',
      builder: (context, json, _) =>
          PublishedSiteScreen(data: SiteData.fromJson(json)),
    ),
  );
}

/// The multi-page jewellery website for [data]. As a [preview] from the
/// Website Builder it is framed with a browser bar and a close button.
class PublishedSiteScreen extends StatefulWidget {
  final SiteData data;
  final bool preview;
  const PublishedSiteScreen({
    super.key,
    required this.data,
    this.preview = false,
  });

  @override
  State<PublishedSiteScreen> createState() => _PublishedSiteScreenState();
}

class _PublishedSiteScreenState extends State<PublishedSiteScreen> {
  SitePage _page = SitePage.home;
  final _scroll = ScrollController();

  void _navigate(SitePage p) {
    setState(() => _page = p);
    _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _body(SiteData data) {
    switch (_page) {
      case SitePage.home:
        return SiteHomePage(data: data, onNavigate: _navigate);
      case SitePage.collections:
        return SiteCollectionsPage(data: data);
      case SitePage.featured:
        return SiteFeaturedPage(data: data, onNavigate: _navigate);
      case SitePage.about:
        return SiteAboutPage(data: data);
      case SitePage.gallery:
        return SiteGalleryPage(data: data);
      case SitePage.offers:
        return SiteOffersPage(data: data, onNavigate: _navigate);
      case SitePage.contact:
        return SiteContactPage(data: data);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2B2B2B),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.data,
          builder: (context, _) {
            final data = widget.data;
            return Column(
              children: [
                if (widget.preview)
                  _BrowserBar(
                    domain: data.publicUrl,
                    onClose: () => Navigator.pop(context),
                  ),
                Expanded(
                  child: Container(
                    color: Colors.white,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      child: Column(
                        children: [
                          SiteAnnouncementBar(data),
                          SiteNavBar(
                            data: data,
                            current: _page,
                            onNavigate: _navigate,
                          ),
                          _body(data),
                          SiteFooter(data),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BrowserBar extends StatelessWidget {
  final String domain;
  final VoidCallback onClose;
  const _BrowserBar({required this.domain, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      color: const Color(0xFF3A3A3A),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _dot(const Color(0xFFFF5F57)),
          _dot(const Color(0xFFFEBC2E)),
          _dot(const Color(0xFF28C840)),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF555555),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const Icon(Icons.lock, size: 13, color: Colors.white70),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      domain,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Close preview',
            onPressed: onClose,
            icon: const Icon(Icons.close, color: Colors.white70, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 12,
    height: 12,
    margin: const EdgeInsets.only(right: 7),
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}
