import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/storefront_colors.dart';
import '../../core/app_images.dart';
import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../data/api_client.dart';
import '../../data/plan_store.dart';
import '../../data/shop_store.dart';
import '../../data/session_store.dart';
import '../../shell/app_shell.dart';
import '../subscription/subscription_onboarding_screen.dart';
import '../vendor_dashboard/vendor_login_screen.dart';

part 'shop_sections.dart';

/// Max content width and desktop side padding (matches the navbar).
const double _kMaxWidth = 1600;
const double _kSidePad = 36;

/// Pages of the public website — one per navbar menu item.
enum SitePage {
  home('/', 'Home'),
  shop('/shop', 'Shop'),
  how('/how-it-works', 'How it works'),
  features('/features', 'Features'),
  pricing('/pricing', 'Pricing'),
  contact('/contact', 'Contact'),
  wishlist('/wishlist', 'Wishlist', inMenu: false),
  cart('/cart', 'Cart', inMenu: false);

  final String path;
  final String label;

  /// Shown as a navbar menu item (wishlist / cart use navbar icons instead).
  final bool inMenu;
  const SitePage(this.path, this.label, {this.inMenu = true});

  static List<SitePage> get menu => [
    for (final p in values)
      if (p.inMenu) p,
  ];
}

/// Public marketing / company-profile website. Each navbar menu opens its
/// own page ([SitePage]); all pages share the navbar and footer.
class CompanyProfileScreen extends StatefulWidget {
  final SitePage page;
  const CompanyProfileScreen({super.key, this.page = SitePage.home});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    ShopStore.instance.load();
    if (widget.page == SitePage.pricing) PlanStore.instance.load();
  }

  /// Opens [p] as its own page (or scrolls to top if already there).
  void _go(SitePage p) {
    if (p == widget.page) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
      return;
    }
    GoRouter.maybeOf(context)?.go(p.path);
  }

  void _getStarted([int plan = 1]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubscriptionOnboardingScreen(initialPlan: plan),
      ),
    );
  }

  Future<void> _vendorLogin() async {
    await SessionStore.vendor.load();
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SessionStore.vendor.signedIn
            ? const AppShell(area: AppArea.vendor)
            : const VendorLoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Widget> _pageBody(bool isWide) {
    final banner = _PageBanner(
      page: widget.page,
      isWide: isWide,
      onHome: () => _go(SitePage.home),
    );
    return switch (widget.page) {
      SitePage.home => [
        _HeroSlider(onGetStarted: _getStarted, isWide: isWide),
        _ShopSection(isWide: isWide, onNav: _go, limit: 6),
        _IntroSection(isWide: isWide),
        _GallerySection(isWide: isWide),
        _VendorSection(isWide: isWide, onGetStarted: _getStarted),
      ],
      SitePage.shop => [banner, _ShopSection(isWide: isWide, onNav: _go)],
      SitePage.wishlist => [
        banner,
        _WishlistSection(isWide: isWide, onNav: _go),
      ],
      SitePage.cart => [banner, _CartSection(isWide: isWide, onNav: _go)],
      SitePage.how => [
        banner,
        _HowItWorksSection(isWide: isWide),
        _VendorSection(isWide: isWide, onGetStarted: _getStarted),
      ],
      SitePage.features => [
        banner,
        _FeaturesSection(isWide: isWide),
        _GallerySection(isWide: isWide),
      ],
      SitePage.pricing => [
        banner,
        _PricingSection(isWide: isWide, onChoose: _getStarted),
      ],
      SitePage.contact => [
        banner,
        _ContactCards(isWide: isWide),
        _ContactSection(isWide: isWide),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    // Full pill menu needs room; narrower screens use the drawer menu.
    final fullNav = MediaQuery.sizeOf(context).width >= 1180;

    final base = Theme.of(context);
    final rounded12 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return Theme(
      data: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: SfColors.burgundy,
          secondary: SfColors.gold,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: rounded12,
            textStyle: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(shape: rounded12),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: SfColors.ink),
        ),
      ),
      child: Scaffold(
        backgroundColor: SfColors.surface,
        drawer: fullNav ? null : _buildDrawer(),
        body: Builder(
          builder: (context) {
            return Column(
              children: [
                _NavBar(
                  isWide: fullNav,
                  current: widget.page,
                  onNav: _go,
                  onVendorLogin: _vendorLogin,
                  onGetStarted: _getStarted,
                  onMenu: () => Scaffold.of(context).openDrawer(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      children: [
                        ..._pageBody(isWide),
                        _Footer(
                          isWide: isWide,
                          onNav: _go,
                          onGetStarted: _getStarted,
                          onVendorLogin: _vendorLogin,
                        ),
                      ],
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

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: SfColors.burgundy,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final p in [
              ...SitePage.menu,
              SitePage.wishlist,
              SitePage.cart,
            ])
              _drawerItem(p.label, () {
                Navigator.pop(context);
                _go(p);
              }, active: p == widget.page),
            const Divider(color: Colors.white24),
            _drawerItem('Vendor Login', () {
              Navigator.pop(context);
              _vendorLogin();
            }),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: SfColors.gold,
                  foregroundColor: SfColors.burgundyDark,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _getStarted();
                },
                child: const Text('Become a Vendor'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(String label, VoidCallback onTap, {bool active = false}) =>
      ListTile(
        title: Text(
          label,
          style: TextStyle(
            color: active ? SfColors.gold : Colors.white,
            fontWeight: active ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        onTap: onTap,
      );
}

// ---------------------------------------------------------------------------
// NAVBAR
// ---------------------------------------------------------------------------
class _NavBar extends StatelessWidget {
  final bool isWide;
  final SitePage current;
  final ValueChanged<SitePage> onNav;
  final VoidCallback onVendorLogin, onMenu;
  final void Function([int]) onGetStarted;

  const _NavBar({
    required this.isWide,
    required this.current,
    required this.onNav,
    required this.onVendorLogin,
    required this.onGetStarted,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      color: SfColors.surface,
      child: Container(
        height: 68,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: SfColors.line)),
          boxShadow: SfColors.shadowSm,
          color: SfColors.surface,
        ),
        padding: EdgeInsets.symmetric(horizontal: isWide ? _kSidePad : 16),
        child: Row(
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => onNav(SitePage.home),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SfColors.burgundy,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: SfColors.shadowSm,
                      ),
                      child: const Icon(
                        Icons.diamond_outlined,
                        color: Color(0xFFD4B06A),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Jewel Platform',
                      style: GoogleFonts.playfairDisplay(
                        color: SfColors.burgundy,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: isWide
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        children: [
                          // Gemini-style pill tab bar for the menu pages.
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: SfColors.ivory,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: SfColors.line),
                            ),
                            child: Row(
                              children: [
                                for (final p in SitePage.menu)
                                  _NavLink(
                                    p.label,
                                    () => onNav(p),
                                    active: p == current,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _ShopIcons(current: current, onNav: onNav),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: onVendorLogin,
                            child: const Text(
                              'Vendor Login',
                              style: TextStyle(color: SfColors.inkSoft),
                            ),
                          ),
                          const SizedBox(width: 6),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: SfColors.burgundy,
                              shape: const StadiumBorder(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                            ),
                            onPressed: () => onGetStarted(),
                            child: const Text('Become a Vendor'),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _ShopIcons(current: current, onNav: onNav),
                        IconButton(
                          onPressed: onMenu,
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: SfColors.burgundy,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool active;
  const _NavLink(this.label, this.onTap, {this.active = false});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: active ? SfColors.burgundy : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active ? SfColors.shadowSm : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: active ? Colors.white : const Color(0xFF57534E),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PAGE BANNER (inner pages) — Gemini-style charcoal card with gold glow
// ---------------------------------------------------------------------------
class _PageBanner extends StatelessWidget {
  /// Background of the section right below, so the banner blends in.
  Color get _bg => switch (page) {
    SitePage.how || SitePage.pricing || SitePage.cart => SfColors.ivory,
    _ => SfColors.surface,
  };
  final SitePage page;
  final bool isWide;
  final VoidCallback onHome;
  const _PageBanner({
    required this.page,
    required this.isWide,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: _bg,
      padding: EdgeInsets.fromLTRB(
        isWide ? _kSidePad : 16,
        isWide ? 28 : 16,
        isWide ? _kSidePad : 16,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kMaxWidth),
          child: Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: SfColors.burgundy,
              borderRadius: BorderRadius.circular(24),
              boxShadow: SfColors.shadowLg,
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topRight,
                        radius: 2.4,
                        colors: [Color(0x40C59B47), Color(0x00C59B47)],
                        stops: [0, 0.6],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(isWide ? 40 : 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: onHome,
                              child: const Text(
                                'Home',
                                style: TextStyle(
                                  color: SfColors.goldSoft,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFFA8A29E),
                            ),
                          ),
                          Text(
                            page.label,
                            style: const TextStyle(
                              color: Color(0xFFD6D3D1),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        page.label,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: isWide ? 40 : 28,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gemini-style card: white, gold-100 border, rounded-3xl, soft shadow that
/// lifts on hover.
class _SfCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color border;
  final double borderWidth;
  const _SfCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.border = SfColors.line,
    this.borderWidth = 1,
  });

  @override
  State<_SfCard> createState() => _SfCardState();
}

class _SfCardState extends State<_SfCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: SfColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: widget.border, width: widget.borderWidth),
          boxShadow: _hover
              ? const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ]
              : SfColors.shadowSm,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Grid of cards laid out in rows whose height follows the content
/// (Gemini `grid gap-5`); cards in the same row share the tallest height.
class _CardGrid extends StatelessWidget {
  final int cols;
  final int count;
  final Widget Function(BuildContext context, int i) builder;
  static const double gap = 20;
  const _CardGrid({
    required this.cols,
    required this.count,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < count; start += cols) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var c = 0; c < cols; c++) ...[
                if (c > 0) SizedBox(width: gap),
                Expanded(
                  child: start + c < count
                      ? builder(context, start + c)
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
      if (start + cols < count) rows.add(SizedBox(height: gap));
    }
    return Column(children: rows);
  }
}

/// Rounded image tile that zooms slightly on hover (Gemini product image).
class _ZoomImage extends StatefulWidget {
  final String asset;
  final double? height;
  const _ZoomImage(this.asset, {this.height});

  @override
  State<_ZoomImage> createState() => _ZoomImageState();
}

class _ZoomImageState extends State<_ZoomImage> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: widget.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SfColors.ivory,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: SfColors.line),
          boxShadow: _hover
              ? const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ]
              : SfColors.shadowSm,
        ),
        child: AnimatedScale(
          scale: _hover ? 1.05 : 1,
          duration: const Duration(milliseconds: 300),
          child: Image.asset(
            widget.asset,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HERO SLIDER
// ---------------------------------------------------------------------------
class _HeroSlide {
  final String image, title, subtitle;
  const _HeroSlide(this.image, this.title, this.subtitle);
}

const _slides = [
  _HeroSlide(
    AppImages.hero1,
    'Run your entire jewellery business in one place',
    'Billing, inventory, customers, daily rates and reports — fast and simple.',
  ),
  _HeroSlide(
    AppImages.hero2,
    'Sell online with a marketplace & your own website',
    'List your collections, build a premium website and reach more buyers.',
  ),
  _HeroSlide(
    AppImages.hero3,
    'Made for jewellers, by people who get the trade',
    'Gold rate calculations, making charges, GST and cheque tracking built in.',
  ),
];

class _HeroSlider extends StatefulWidget {
  final void Function([int]) onGetStarted;
  final bool isWide;
  const _HeroSlider({required this.onGetStarted, required this.isWide});

  @override
  State<_HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<_HeroSlider> {
  final _ctrl = PageController();
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final next = (_index + 1) % _slides.length;
      _ctrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.isWide ? 460.0 : 520.0;
    return SizedBox(
      height: h,
      child: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _index = i),
            itemCount: _slides.length,
            itemBuilder: (context, i) {
              final s = _slides[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(s.image, fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          SfColors.burgundy.withValues(alpha: 0.94),
                          SfColors.burgundy.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                  // Soft gold glow from the top-right corner.
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topRight,
                        radius: 1.6,
                        colors: [Color(0x40C59B47), Color(0x00C59B47)],
                        stops: [0, 0.6],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.isWide ? _kSidePad : 24,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: SfColors.gold.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: SfColors.gold.withValues(alpha: 0.4),
                                ),
                              ),
                              child: const Text(
                                'JEWELLERY BUSINESS SOFTWARE',
                                style: TextStyle(
                                  color: SfColors.goldSoft,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              s.title,
                              style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontSize: widget.isWide ? 42 : 28,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              s.subtitle,
                              style: const TextStyle(
                                color: Color(0xFFD6D3D1), // stone-300
                                fontSize: 16,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: SfColors.gold,
                                    foregroundColor: SfColors.burgundy,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                  ),
                                  onPressed: () => widget.onGetStarted(),
                                  child: const Text(
                                    'Get Started',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color: SfColors.gold.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                  ),
                                  onPressed: () => widget.onGetStarted(),
                                  child: const Text('View Plans'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 26 : 10,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? SfColors.gold : Colors.white54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared section scaffold
// ---------------------------------------------------------------------------
class _Section extends StatelessWidget {
  final Color color;
  final Widget child;
  final bool isWide;
  const _Section({
    required this.color,
    required this.child,
    required this.isWide,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? _kSidePad : 22,
        vertical: isWide ? 64 : 44,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kMaxWidth),
          child: child,
        ),
      ),
    );
  }
}

class _Eyebrow extends StatelessWidget {
  final String text;
  const _Eyebrow(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      color: SfColors.goldDeep,
      fontWeight: FontWeight.w700,
      fontSize: 12,
      letterSpacing: 1.4,
    ),
  );
}

class _Heading extends StatelessWidget {
  final String text;
  final bool isWide;
  const _Heading(this.text, {required this.isWide});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.playfairDisplay(
      color: SfColors.burgundy,
      fontSize: isWide ? 32 : 24,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
  );
}

// ---------------------------------------------------------------------------
// INTRO
// ---------------------------------------------------------------------------
class _IntroSection extends StatelessWidget {
  final bool isWide;
  const _IntroSection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Eyebrow('About the software'),
        const SizedBox(height: 10),
        _Heading(
          'One platform to manage & grow your jewellery shop',
          isWide: isWide,
        ),
        const SizedBox(height: 14),
        const Text(
          'Jewel Platform is an all-in-one management and marketplace software built for '
          'jewellers. It replaces manual registers and scattered tools with one simple '
          'dashboard — handle daily billing with live gold/silver rates, keep your stock '
          'and catalogue organised, track customers, payments and cheques, and take your '
          'shop online with a marketplace listing and your own website.',
          style: TextStyle(color: SfColors.ink, fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 24,
          runSpacing: 14,
          children: const [
            _MiniStat('5', 'Core modules'),
            _MiniStat('100%', 'Online + offline'),
            _MiniStat('GST', 'Ready billing'),
          ],
        ),
      ],
    );

    final image = _ZoomImage(AppImages.shop, height: 320);

    return _Section(
      color: SfColors.surface,
      isWide: isWide,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 6, child: text),
                const SizedBox(width: 44),
                Expanded(flex: 5, child: image),
              ],
            )
          : Column(children: [text, const SizedBox(height: 26), image]),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  const _MiniStat(this.value, this.label);
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: SfColors.burgundy,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: SfColors.inkSoft, fontSize: 12),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// HOW IT WORKS
// ---------------------------------------------------------------------------
class _HowItWorksSection extends StatelessWidget {
  final bool isWide;
  const _HowItWorksSection({required this.isWide});

  static const _steps = [
    [
      '1',
      'Sign up & choose a plan',
      Icons.verified_user_rounded,
      'Pick a subscription that fits your shop. Your vendor workspace unlocks instantly.',
    ],
    [
      '2',
      'Set up your shop & catalogue',
      Icons.inventory_2_rounded,
      'Add products, metal rates, making charges and staff. Import or create your catalogue.',
    ],
    [
      '3',
      'Bill & sell every day',
      Icons.point_of_sale_rounded,
      'Use fast POS billing with live rates, GST and cheque tracking for walk-in customers.',
    ],
    [
      '4',
      'Go online & grow',
      Icons.public_rounded,
      'Publish to the marketplace and launch your own multi-page website to reach more buyers.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 4 : 1;
    return _Section(
      color: SfColors.ivory,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('How it is used')),
          const SizedBox(height: 10),
          Center(
            child: _Heading(
              'From sign-up to selling in 4 steps',
              isWide: isWide,
            ),
          ),
          const SizedBox(height: 30),
          _CardGrid(
            cols: cols,
            count: _steps.length,
            builder: (context, i) {
              final s = _steps[i];
              return _SfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: SfColors.burgundy,
                          child: Text(
                            s[0] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(s[2] as IconData, color: SfColors.gold, size: 24),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s[1] as String,
                      style: GoogleFonts.playfairDisplay(
                        color: SfColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s[3] as String,
                      style: const TextStyle(
                        color: SfColors.inkSoft,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FEATURES
// ---------------------------------------------------------------------------
class _FeaturesSection extends StatelessWidget {
  final bool isWide;
  const _FeaturesSection({required this.isWide});

  static const _features = [
    [
      Icons.point_of_sale_rounded,
      'Billing / POS',
      'Fast invoicing with live metal rates, making charges, GST and discounts.',
    ],
    [
      Icons.inventory_2_rounded,
      'Inventory & Catalogue',
      'Track stock, low-stock alerts, barcodes and product variants.',
    ],
    [
      Icons.storefront_rounded,
      'Marketplace',
      'List your collections and sell to buyers across the platform.',
    ],
    [
      Icons.language_rounded,
      'Website Builder',
      'Launch a premium, multi-page jewellery website — no coding.',
    ],
    [
      Icons.trending_up_rounded,
      'Daily Rates & Reports',
      'Update gold/silver rates and see sales, dues and profit reports.',
    ],
    [
      Icons.groups_rounded,
      'Customers & Network',
      'Manage customers, vendor network, payments and cheque tracking.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 3 : 1;
    return _Section(
      color: SfColors.surface,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('Features')),
          const SizedBox(height: 10),
          Center(
            child: _Heading('Everything a jeweller needs', isWide: isWide),
          ),
          const SizedBox(height: 30),
          _CardGrid(
            cols: cols,
            count: _features.length,
            builder: (context, i) {
              final f = _features[i];
              return _SfCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: SfColors.beige,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        f[0] as IconData,
                        color: SfColors.burgundy,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      f[1] as String,
                      style: GoogleFonts.playfairDisplay(
                        color: SfColors.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: Text(
                        f[2] as String,
                        style: const TextStyle(
                          color: SfColors.inkSoft,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GALLERY
// ---------------------------------------------------------------------------
class _GallerySection extends StatelessWidget {
  final bool isWide;
  const _GallerySection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 4 : 2;
    return _Section(
      color: SfColors.ivory,
      isWide: isWide,
      child: Column(
        children: [
          const _Eyebrow('Showcase'),
          const SizedBox(height: 10),
          _Heading('Present your collections beautifully', isWide: isWide),
          const SizedBox(height: 26),
          GridView.count(
            crossAxisCount: cols,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 20,
            crossAxisSpacing: 20,
            children: [for (final img in AppImages.gallery) _ZoomImage(img)],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// FOR VENDORS
// ---------------------------------------------------------------------------
class _VendorSection extends StatelessWidget {
  final bool isWide;
  final void Function([int]) onGetStarted;
  const _VendorSection({required this.isWide, required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    final image = _ZoomImage(AppImages.necklace, height: 340);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const _Eyebrow('For vendors'),
        const SizedBox(height: 10),
        _Heading('Become a vendor & get your own workspace', isWide: isWide),
        const SizedBox(height: 14),
        const Text(
          'After you choose a subscription, your private vendor dashboard is unlocked — '
          'with billing, inventory, orders, payments, marketplace listing and website builder. '
          'Everything is ready to use from day one.',
          style: TextStyle(color: SfColors.ink, fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 16),
        ..._benefit('Private, secure dashboard for your shop'),
        ..._benefit('Subscription unlocks all vendor tools'),
        ..._benefit('Upgrade or downgrade your plan anytime'),
        const SizedBox(height: 22),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: SfColors.burgundy,
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          ),
          onPressed: () => onGetStarted(),
          child: const Text('Choose a plan & start'),
        ),
      ],
    );

    return _Section(
      color: SfColors.surface,
      isWide: isWide,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: image),
                const SizedBox(width: 44),
                Expanded(flex: 6, child: text),
              ],
            )
          : Column(children: [text, const SizedBox(height: 24), image]),
    );
  }

  List<Widget> _benefit(String s) => [
    Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: SfColors.darkGreen,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              s,
              style: const TextStyle(
                color: SfColors.ink,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// PRICING
// ---------------------------------------------------------------------------
class _PricingSection extends StatelessWidget {
  final bool isWide;
  final void Function([int]) onChoose;
  const _PricingSection({required this.isWide, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 3 : 1;
    return _Section(
      color: SfColors.ivory,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('Pricing')),
          const SizedBox(height: 10),
          Center(
            child: _Heading(
              'Subscribe to unlock your workspace',
              isWide: isWide,
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Vendors get access after subscribing. Pick the plan that fits you.',
              style: TextStyle(color: SfColors.inkSoft, fontSize: 13),
            ),
          ),
          const SizedBox(height: 28),
          ListenableBuilder(
            listenable: PlanStore.instance,
            builder: (context, _) {
              final plans = PlanStore.instance.plans;
              final error = PlanStore.instance.error;
              if (plans.isEmpty) {
                return error == null
                    ? const Center(child: CircularProgressIndicator())
                    : ErrorRetry(
                        message: error,
                        onRetry: PlanStore.instance.load,
                      );
              }
              return _CardGrid(
                cols: cols,
                count: plans.length,
                builder: (context, i) {
                  final p = plans[i];
                  return _SfCard(
                    padding: const EdgeInsets.all(24),
                    border: p.popular ? SfColors.gold : SfColors.line,
                    borderWidth: p.popular ? 2 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.name,
                                style: GoogleFonts.playfairDisplay(
                                  color: SfColors.ink,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (p.popular)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: SfColors.gold,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'POPULAR',
                                  style: TextStyle(
                                    color: SfColors.burgundyDark,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              p.price,
                              style: const TextStyle(
                                color: SfColors.burgundy,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              p.period,
                              style: const TextStyle(
                                color: SfColors.inkSoft,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22, color: SfColors.line),
                        Column(
                          children: [
                            for (final f in p.features)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_rounded,
                                      color: SfColors.darkGreen,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        f,
                                        style: const TextStyle(
                                          color: SfColors.ink,
                                          fontSize: 12.5,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const Spacer(),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: p.popular
                                  ? SfColors.burgundy
                                  : SfColors.surface,
                              foregroundColor: p.popular
                                  ? Colors.white
                                  : SfColors.burgundy,
                              side: p.popular
                                  ? null
                                  : const BorderSide(color: SfColors.burgundy),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            onPressed: () => onChoose(i),
                            child: const Text('Choose plan'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CONTACT
// ---------------------------------------------------------------------------
class _ContactSection extends StatelessWidget {
  final bool isWide;
  const _ContactSection({required this.isWide});

  @override
  Widget build(BuildContext context) {
    return _Section(
      color: SfColors.burgundy,
      isWide: isWide,
      child: Column(
        children: [
          const Text(
            'Ready to grow your jewellery business?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Talk to us or start your subscription today.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 26,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: const [
              _ContactChip(Icons.phone_rounded, '+91 98765 43210'),
              _ContactChip(Icons.email_rounded, 'hello@jewelplatform.in'),
              _ContactChip(Icons.location_on_rounded, 'Jaipur, Rajasthan'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Contact page: the same contact details shown as Gemini-style cards.
class _ContactCards extends StatelessWidget {
  final bool isWide;
  const _ContactCards({required this.isWide});

  static const _items = [
    (Icons.phone_rounded, 'Phone', '+91 98765 43210'),
    (Icons.email_rounded, 'Email', 'hello@jewelplatform.in'),
    (Icons.location_on_rounded, 'Address', 'Jaipur, Rajasthan'),
  ];

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final it in _items)
        _SfCard(
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: SfColors.burgundy,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(it.$1, color: const Color(0xFFD4B06A), size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      it.$2.toUpperCase(),
                      style: const TextStyle(
                        color: SfColors.inkSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      it.$3,
                      style: GoogleFonts.inter(
                        color: SfColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
    return _Section(
      color: SfColors.surface,
      isWide: isWide,
      child: isWide
          ? Row(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  if (i > 0) const SizedBox(width: 20),
                  Expanded(child: cards[i]),
                ],
              ],
            )
          : Column(
              children: [
                for (final c in cards) ...[c, const SizedBox(height: 16)],
              ],
            ),
    );
  }
}

class _ContactChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ContactChip(this.icon, this.label);
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: SfColors.gold, size: 20),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// FOOTER
// ---------------------------------------------------------------------------
class _Footer extends StatelessWidget {
  final bool isWide;
  final ValueChanged<SitePage> onNav;
  final void Function([int]) onGetStarted;
  final VoidCallback onVendorLogin;
  const _Footer({
    required this.isWide,
    required this.onNav,
    required this.onGetStarted,
    required this.onVendorLogin,
  });

  @override
  Widget build(BuildContext context) {
    final cols = [
      _footerCol('Product', [
        _FooterLink('Features', () => onNav(SitePage.features)),
        _FooterLink('Pricing', () => onNav(SitePage.pricing)),
        _FooterLink('Marketplace', () => onNav(SitePage.shop)),
        _FooterLink('Website Builder', () => onVendorLogin()),
      ]),
      _footerCol('Company', [
        _FooterLink('About us', () => onNav(SitePage.home)),
        _FooterLink('How it works', () => onNav(SitePage.how)),
        _FooterLink('Contact', () => onNav(SitePage.contact)),
        const _FooterLink('Careers', null),
      ]),
      _footerCol('Access', [
        _FooterLink('Become a Vendor', () => onGetStarted()),
        _FooterLink('Vendor Login', onVendorLogin),
      ]),
    ];

    return Container(
      width: double.infinity,
      color: SfColors.burgundyDark,
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? _kSidePad : 22,
        vertical: 40,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: _brand()),
                    Expanded(flex: 2, child: cols[0]),
                    Expanded(flex: 2, child: cols[1]),
                    Expanded(flex: 2, child: cols[2]),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _brand(),
                    const SizedBox(height: 24),
                    ...cols.expand((c) => [c, const SizedBox(height: 20)]),
                  ],
                ),
              const SizedBox(height: 28),
              const Divider(color: Colors.white24),
              const SizedBox(height: 12),
              const Text(
                '© 2026 Jewel Platform. All rights reserved.',
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: SfColors.gold,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.diamond_rounded,
                color: SfColors.burgundyDark,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Jewel Platform',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const SizedBox(
          width: 300,
          child: Text(
            'The all-in-one management & marketplace software built for jewellers — '
            'billing, catalogue, marketplace and website in one place.',
            style: TextStyle(color: Colors.white60, fontSize: 13, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _footerCol(String title, List<_FooterLink> links) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 14),
        ...links,
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _FooterLink(this.label, this.onTap);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 13),
        ),
      ),
    );
  }
}
