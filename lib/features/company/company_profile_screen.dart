import 'dart:async';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../core/app_images.dart';
import '../../shell/app_shell.dart';
import '../subscription/subscription_onboarding_screen.dart';

/// Public marketing / company-profile landing page served at the site root.
/// Explains what the software is and how it is used, then funnels vendors
/// into the subscription flow before they get workspace access.
class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final _scroll = ScrollController();
  final _featuresKey = GlobalKey();
  final _howKey = GlobalKey();
  final _pricingKey = GlobalKey();
  final _contactKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
  }

  void _getStarted([int plan = 1]) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SubscriptionOnboardingScreen(initialPlan: plan),
    ));
  }

  void _vendorLogin() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => const AppShell(area: AppArea.vendor),
    ));
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: AppColors.surface,
      drawer: isWide ? null : _buildDrawer(),
      body: Builder(builder: (context) {
        return Column(
          children: [
            _NavBar(
              isWide: isWide,
              onHome: () => _scroll.animateTo(0,
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeInOut),
              onFeatures: () => _scrollTo(_featuresKey),
              onHow: () => _scrollTo(_howKey),
              onPricing: () => _scrollTo(_pricingKey),
              onContact: () => _scrollTo(_contactKey),
              onVendorLogin: _vendorLogin,
              onGetStarted: _getStarted,
              onMenu: () => Scaffold.of(context).openDrawer(),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  children: [
                    _HeroSlider(onGetStarted: _getStarted, isWide: isWide),
                    _IntroSection(isWide: isWide),
                    Container(
                        key: _howKey, child: _HowItWorksSection(isWide: isWide)),
                    Container(
                        key: _featuresKey,
                        child: _FeaturesSection(isWide: isWide)),
                    _GallerySection(isWide: isWide),
                    _VendorSection(isWide: isWide, onGetStarted: _getStarted),
                    Container(
                      key: _pricingKey,
                      child: _PricingSection(
                          isWide: isWide, onChoose: _getStarted),
                    ),
                    Container(
                        key: _contactKey, child: _ContactSection(isWide: isWide)),
                    _Footer(
                      isWide: isWide,
                      onGetStarted: _getStarted,
                      onVendorLogin: _vendorLogin,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.burgundy,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            _drawerItem('Home', () {
              Navigator.pop(context);
              _scroll.animateTo(0,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut);
            }),
            _drawerItem('How it works', () {
              Navigator.pop(context);
              _scrollTo(_howKey);
            }),
            _drawerItem('Features', () {
              Navigator.pop(context);
              _scrollTo(_featuresKey);
            }),
            _drawerItem('Pricing', () {
              Navigator.pop(context);
              _scrollTo(_pricingKey);
            }),
            _drawerItem('Contact', () {
              Navigator.pop(context);
              _scrollTo(_contactKey);
            }),
            const Divider(color: Colors.white24),
            _drawerItem('Vendor Login', () {
              Navigator.pop(context);
              _vendorLogin();
            }),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.burgundyDark),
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

  Widget _drawerItem(String label, VoidCallback onTap) => ListTile(
        title: Text(label, style: const TextStyle(color: Colors.white)),
        onTap: onTap,
      );
}

// ---------------------------------------------------------------------------
// NAVBAR
// ---------------------------------------------------------------------------
class _NavBar extends StatelessWidget {
  final bool isWide;
  final VoidCallback onHome,
      onFeatures,
      onHow,
      onPricing,
      onContact,
      onVendorLogin,
      onMenu;
  final void Function([int]) onGetStarted;

  const _NavBar({
    required this.isWide,
    required this.onHome,
    required this.onFeatures,
    required this.onHow,
    required this.onPricing,
    required this.onContact,
    required this.onVendorLogin,
    required this.onGetStarted,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      color: AppColors.surface,
      child: Container(
        height: 68,
        padding: EdgeInsets.symmetric(horizontal: isWide ? 36 : 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.burgundy,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.diamond_rounded,
                  color: AppColors.gold, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('Jewel Platform',
                style: TextStyle(
                    color: AppColors.burgundy,
                    fontWeight: FontWeight.w800,
                    fontSize: 18)),
            Expanded(
              child: isWide
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Row(
                        children: [
                          _NavLink('Home', onHome),
                          _NavLink('How it works', onHow),
                          _NavLink('Features', onFeatures),
                          _NavLink('Pricing', onPricing),
                          _NavLink('Contact', onContact),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: onVendorLogin,
                            child: const Text('Vendor Login',
                                style: TextStyle(color: AppColors.inkSoft)),
                          ),
                          const SizedBox(width: 6),
                          FilledButton(
                            style: FilledButton.styleFrom(
                                backgroundColor: AppColors.burgundy),
                            onPressed: () => onGetStarted(),
                            child: const Text('Become a Vendor'),
                          ),
                        ],
                      ),
                    )
                  : Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        onPressed: onMenu,
                        icon: const Icon(Icons.menu_rounded,
                            color: AppColors.burgundy),
                      ),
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
  const _NavLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text(label,
          style: const TextStyle(
              color: AppColors.ink, fontWeight: FontWeight.w600)),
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
  _HeroSlide(AppImages.hero1, 'Run your entire jewellery business in one place',
      'Billing, inventory, customers, daily rates and reports — fast and simple.'),
  _HeroSlide(AppImages.hero2, 'Sell online with a marketplace & your own website',
      'List your collections, build a premium website and reach more buyers.'),
  _HeroSlide(AppImages.hero3, 'Made for jewellers, by people who get the trade',
      'Gold rate calculations, making charges, GST and cheque tracking built in.'),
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
      _ctrl.animateToPage(next,
          duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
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
                          AppColors.burgundyDark.withValues(alpha: 0.92),
                          AppColors.burgundy.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: widget.isWide ? 60 : 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('JEWELLERY BUSINESS SOFTWARE',
                                  style: TextStyle(
                                      color: AppColors.burgundyDark,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6)),
                            ),
                            const SizedBox(height: 18),
                            Text(s.title,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: widget.isWide ? 40 : 28,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 14),
                            Text(s.subtitle,
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                    height: 1.5)),
                            const SizedBox(height: 26),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.gold,
                                    foregroundColor: AppColors.burgundyDark,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 16),
                                  ),
                                  onPressed: () => widget.onGetStarted(),
                                  child: const Text('Get Started',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700)),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: Colors.white54),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 16),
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
                    color: active ? AppColors.gold : Colors.white54,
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
  const _Section(
      {required this.color, required this.child, required this.isWide});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color,
      padding: EdgeInsets.symmetric(
          horizontal: isWide ? 60 : 22, vertical: isWide ? 64 : 44),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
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
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: const TextStyle(
          color: AppColors.gold,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          letterSpacing: 1.1));
}

class _Heading extends StatelessWidget {
  final String text;
  final bool isWide;
  const _Heading(this.text, {required this.isWide});
  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyle(
          color: AppColors.burgundy,
          fontSize: isWide ? 30 : 24,
          fontWeight: FontWeight.w800,
          height: 1.2));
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
        _Heading('One platform to manage & grow your jewellery shop',
            isWide: isWide),
        const SizedBox(height: 14),
        const Text(
          'Jewel Platform is an all-in-one management and marketplace software built for '
          'jewellers. It replaces manual registers and scattered tools with one simple '
          'dashboard — handle daily billing with live gold/silver rates, keep your stock '
          'and catalogue organised, track customers, payments and cheques, and take your '
          'shop online with a marketplace listing and your own website.',
          style: TextStyle(color: AppColors.ink, fontSize: 15, height: 1.6),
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

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(AppImages.shop,
          height: 320, width: double.infinity, fit: BoxFit.cover),
    );

    return _Section(
      color: AppColors.surface,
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
        Text(value,
            style: const TextStyle(
                color: AppColors.burgundy,
                fontSize: 24,
                fontWeight: FontWeight.w800)),
        Text(label,
            style: const TextStyle(color: AppColors.inkSoft, fontSize: 12)),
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
    ['1', 'Sign up & choose a plan', Icons.verified_user_rounded,
      'Pick a subscription that fits your shop. Your vendor workspace unlocks instantly.'],
    ['2', 'Set up your shop & catalogue', Icons.inventory_2_rounded,
      'Add products, metal rates, making charges and staff. Import or create your catalogue.'],
    ['3', 'Bill & sell every day', Icons.point_of_sale_rounded,
      'Use fast POS billing with live rates, GST and cheque tracking for walk-in customers.'],
    ['4', 'Go online & grow', Icons.public_rounded,
      'Publish to the marketplace and launch your own multi-page website to reach more buyers.'],
  ];

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 4 : 1;
    return _Section(
      color: AppColors.ivory,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('How it is used')),
          const SizedBox(height: 10),
          Center(
            child: _Heading('From sign-up to selling in 4 steps',
                isWide: isWide),
          ),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _steps.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: isWide ? 0.92 : 2.4,
            ),
            itemBuilder: (context, i) {
              final s = _steps[i];
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.burgundy,
                          child: Text(s[0] as String,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const Spacer(),
                        Icon(s[2] as IconData,
                            color: AppColors.gold, size: 24),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(s[1] as String,
                        style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(s[3] as String,
                        style: const TextStyle(
                            color: AppColors.inkSoft,
                            fontSize: 12.5,
                            height: 1.45)),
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
    [Icons.point_of_sale_rounded, 'Billing / POS',
      'Fast invoicing with live metal rates, making charges, GST and discounts.'],
    [Icons.inventory_2_rounded, 'Inventory & Catalogue',
      'Track stock, low-stock alerts, barcodes and product variants.'],
    [Icons.storefront_rounded, 'Marketplace',
      'List your collections and sell to buyers across the platform.'],
    [Icons.language_rounded, 'Website Builder',
      'Launch a premium, multi-page jewellery website — no coding.'],
    [Icons.trending_up_rounded, 'Daily Rates & Reports',
      'Update gold/silver rates and see sales, dues and profit reports.'],
    [Icons.groups_rounded, 'Customers & Network',
      'Manage customers, vendor network, payments and cheque tracking.'],
  ];

  @override
  Widget build(BuildContext context) {
    final cols = isWide ? 3 : 1;
    return _Section(
      color: AppColors.surface,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('Features')),
          const SizedBox(height: 10),
          Center(
              child: _Heading('Everything a jeweller needs',
                  isWide: isWide)),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _features.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: isWide ? 1.7 : 3.0,
            ),
            itemBuilder: (context, i) {
              final f = _features[i];
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.ivory,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.beige,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(f[0] as IconData,
                          color: AppColors.burgundy, size: 22),
                    ),
                    const SizedBox(height: 12),
                    Text(f[1] as String,
                        style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Flexible(
                      child: Text(f[2] as String,
                          style: const TextStyle(
                              color: AppColors.inkSoft,
                              fontSize: 12.5,
                              height: 1.45)),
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
      color: AppColors.ivory,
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
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            children: [
              for (final img in AppImages.gallery)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(img, fit: BoxFit.cover),
                ),
            ],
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
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(AppImages.necklace,
          height: 340, width: double.infinity, fit: BoxFit.cover),
    );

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
          style: TextStyle(color: AppColors.ink, fontSize: 15, height: 1.6),
        ),
        const SizedBox(height: 16),
        ..._benefit('Private, secure dashboard for your shop'),
        ..._benefit('Subscription unlocks all vendor tools'),
        ..._benefit('Upgrade or downgrade your plan anytime'),
        const SizedBox(height: 22),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.burgundy,
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          ),
          onPressed: () => onGetStarted(),
          child: const Text('Choose a plan & start'),
        ),
      ],
    );

    return _Section(
      color: AppColors.surface,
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
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.darkGreen, size: 19),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s,
                    style: const TextStyle(
                        color: AppColors.ink, fontSize: 14, height: 1.4)),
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
      color: AppColors.beige,
      isWide: isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _Eyebrow('Pricing')),
          const SizedBox(height: 10),
          Center(
              child: _Heading('Subscribe to unlock your workspace',
                  isWide: isWide)),
          const SizedBox(height: 8),
          const Center(
            child: Text(
                'Vendors get access after subscribing. Pick the plan that fits you.',
                style: TextStyle(color: AppColors.inkSoft, fontSize: 13)),
          ),
          const SizedBox(height: 28),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: kOnboardingPlans.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 18,
              crossAxisSpacing: 18,
              childAspectRatio: isWide ? 0.78 : 1.35,
            ),
            itemBuilder: (context, i) {
              final p = kOnboardingPlans[i];
              return Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: p.popular ? AppColors.gold : AppColors.line,
                    width: p.popular ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(p.name,
                              style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800)),
                        ),
                        if (p.popular)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.gold,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text('POPULAR',
                                style: TextStyle(
                                    color: AppColors.burgundyDark,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(p.price,
                            style: const TextStyle(
                                color: AppColors.burgundy,
                                fontSize: 26,
                                fontWeight: FontWeight.w800)),
                        Text(p.period,
                            style: const TextStyle(
                                color: AppColors.inkSoft, fontSize: 13)),
                      ],
                    ),
                    const Divider(height: 22, color: AppColors.line),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final f in p.features)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.check_rounded,
                                      color: AppColors.darkGreen, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(f,
                                        style: const TextStyle(
                                            color: AppColors.ink,
                                            fontSize: 12.5,
                                            height: 1.35)),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: p.popular
                              ? AppColors.burgundy
                              : AppColors.surface,
                          foregroundColor: p.popular
                              ? Colors.white
                              : AppColors.burgundy,
                          side: p.popular
                              ? null
                              : const BorderSide(color: AppColors.burgundy),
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
      color: AppColors.burgundy,
      isWide: isWide,
      child: Column(
        children: [
          const Text('Ready to grow your jewellery business?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800)),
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

class _ContactChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ContactChip(this.icon, this.label);
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.gold, size: 20),
        const SizedBox(width: 8),
        Text(label,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// FOOTER
// ---------------------------------------------------------------------------
class _Footer extends StatelessWidget {
  final bool isWide;
  final void Function([int]) onGetStarted;
  final VoidCallback onVendorLogin;
  const _Footer({
    required this.isWide,
    required this.onGetStarted,
    required this.onVendorLogin,
  });

  @override
  Widget build(BuildContext context) {
    final cols = [
      _footerCol('Product', [
        _FooterLink('Features', () {}),
        _FooterLink('Pricing', () => onGetStarted()),
        _FooterLink('Marketplace', () => onVendorLogin()),
        _FooterLink('Website Builder', () => onVendorLogin()),
      ]),
      _footerCol('Company', const [
        _FooterLink('About us', null),
        _FooterLink('How it works', null),
        _FooterLink('Contact', null),
        _FooterLink('Careers', null),
      ]),
      _footerCol('Access', [
        _FooterLink('Become a Vendor', () => onGetStarted()),
        _FooterLink('Vendor Login', onVendorLogin),
      ]),
    ];

    return Container(
      width: double.infinity,
      color: AppColors.burgundyDark,
      padding: EdgeInsets.symmetric(
          horizontal: isWide ? 60 : 22, vertical: 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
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
              const Text('© 2026 Jewel Platform. All rights reserved.',
                  style: TextStyle(color: Colors.white54, fontSize: 12)),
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
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.diamond_rounded,
                  color: AppColors.burgundyDark, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('Jewel Platform',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17)),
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
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14)),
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
        child: Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 13)),
      ),
    );
  }
}
