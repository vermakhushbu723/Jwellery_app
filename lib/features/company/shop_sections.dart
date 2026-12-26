part of 'company_profile_screen.dart';

// ---------------------------------------------------------------------------
// E-COMMERCE: product cards, shop grid, wishlist, cart & checkout
// ---------------------------------------------------------------------------

ShopStore get _shop => ShopStore.instance;

/// Number of product cards per row for the available [width].
int _productCols(double width) => width >= 860
    ? 3
    : width >= 560
    ? 2
    : 1;

void _toast(
  BuildContext context,
  String msg, {
  String? action,
  VoidCallback? onAction,
}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: SfColors.burgundy,
        width: 380,
        duration: const Duration(seconds: 2),
        action: action == null
            ? null
            : SnackBarAction(
                label: action,
                textColor: SfColors.gold,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}

void _addToCart(
  BuildContext context,
  ShopProduct p,
  ValueChanged<SitePage> onNav, [
  int qty = 1,
]) {
  _shop.addToCart(p.id, qty);
  _toast(
    context,
    '${p.name} added to cart',
    action: 'VIEW CART',
    onAction: () => onNav(SitePage.cart),
  );
}

void _toggleWish(BuildContext context, ShopProduct p) {
  _shop.toggleWishlist(p.id);
  _toast(
    context,
    _shop.isWished(p.id) ? 'Added to wishlist' : 'Removed from wishlist',
  );
}

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

/// Photo bundled with the app, or a vendor's https:// link.
class _ProductImage extends StatelessWidget {
  final String image;
  const _ProductImage(this.image);

  @override
  Widget build(BuildContext context) => image.startsWith('https://')
      ? Image.network(
          image,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Center(
            child: Icon(Icons.diamond_outlined, color: SfColors.gold),
          ),
        )
      : Image.asset(image, fit: BoxFit.cover);
}

/// Catalogue loading / failed state shared by shop, wishlist and cart.
class _ShopStatus extends StatelessWidget {
  const _ShopStatus();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: _shop.error == null
        ? const Center(child: CircularProgressIndicator())
        : ErrorRetry(message: _shop.error!, onRetry: _shop.load),
  );
}

class _CountBadge extends StatelessWidget {
  final int count;
  final Widget child;
  const _CountBadge({required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (count > 0)
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: SfColors.gold,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: SfColors.burgundyDark,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Wishlist + cart icon buttons with live counts (navbar).
class _ShopIcons extends StatelessWidget {
  final SitePage current;
  final ValueChanged<SitePage> onNav;
  const _ShopIcons({required this.current, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _shop,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _CountBadge(
            count: _shop.wishlistCount,
            child: IconButton(
              tooltip: 'Wishlist',
              onPressed: () => onNav(SitePage.wishlist),
              icon: Icon(
                current == SitePage.wishlist
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: SfColors.burgundy,
              ),
            ),
          ),
          _CountBadge(
            count: _shop.cartCount,
            child: IconButton(
              tooltip: 'Cart',
              onPressed: () => onNav(SitePage.cart),
              icon: Icon(
                current == SitePage.cart
                    ? Icons.shopping_bag_rounded
                    : Icons.shopping_bag_outlined,
                color: SfColors.burgundy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  final double rating;
  final int reviews;
  const _Stars(this.rating, this.reviews);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: SfColors.darkGreen,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.star_rounded, size: 12, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '($reviews)',
          style: const TextStyle(fontSize: 11, color: SfColors.inkSoft),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  final ShopProduct p;
  final double size;
  const _PriceRow(this.p, {this.size = 17});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 8,
      runSpacing: 2,
      children: [
        Text(
          Fmt.money(p.price),
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w800,
            color: SfColors.ink,
          ),
        ),
        if (p.discountPct > 0) ...[
          Text(
            Fmt.money(p.mrp),
            style: const TextStyle(
              fontSize: 12,
              color: SfColors.inkSoft,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Text(
            '${p.discountPct}% off',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: SfColors.darkGreen,
            ),
          ),
        ],
      ],
    );
  }
}

/// − qty + stepper.
class _QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  final bool dense;
  const _QtyStepper({
    required this.qty,
    required this.onChanged,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final h = dense ? 36.0 : 42.0;
    Widget btn(IconData icon, VoidCallback onTap, String tip) => Tooltip(
      message: tip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: h,
          height: h,
          child: Icon(icon, size: 16, color: SfColors.burgundy),
        ),
      ),
    );
    return Container(
      height: h,
      decoration: BoxDecoration(
        color: SfColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SfColors.lineStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          btn(Icons.remove_rounded, () => onChanged(qty - 1), 'Decrease'),
          SizedBox(
            width: 28,
            child: Text(
              '$qty',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          btn(Icons.add_rounded, () => onChanged(qty + 1), 'Increase'),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  const _RoundIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = SfColors.burgundy,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 1,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PRODUCT CARD (Gemini-style)
// ---------------------------------------------------------------------------
class _ProductCard extends StatefulWidget {
  final ShopProduct p;
  final ValueChanged<SitePage> onNav;
  const _ProductCard(this.p, {required this.onNav});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _hover = false;

  void _quickView() => showDialog(
    context: context,
    builder: (_) => _QuickView(widget.p, onNav: widget.onNav),
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: SfColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: SfColors.line),
          boxShadow: _hover
              ? const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ]
              : SfColors.shadowSm,
        ),
        child: ListenableBuilder(
          listenable: _shop,
          builder: (context, _) {
            final qty = _shop.qtyOf(p.id);
            final wished = _shop.isWished(p.id);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Image
                AspectRatio(
                  aspectRatio: 1.15,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onTap: _quickView,
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: ColoredBox(
                            color: SfColors.ivory,
                            child: AnimatedScale(
                              scale: _hover ? 1.05 : 1,
                              duration: const Duration(milliseconds: 300),
                              child: _ProductImage(p.image),
                            ),
                          ),
                        ),
                      ),
                      if (p.badge != null)
                        Positioned(
                          left: 12,
                          top: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: SfColors.burgundy,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              p.badge!,
                              style: const TextStyle(
                                color: SfColors.goldSoft,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 12,
                        top: 12,
                        child: _RoundIcon(
                          tooltip: wished
                              ? 'Remove from wishlist'
                              : 'Add to wishlist',
                          icon: wished
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: wished ? SfColors.mutedRed : SfColors.burgundy,
                          onTap: () => _toggleWish(context, p),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: AnimatedOpacity(
                          opacity: _hover ? 1 : 0.85,
                          duration: const Duration(milliseconds: 200),
                          child: _RoundIcon(
                            tooltip: 'Quick view',
                            icon: Icons.visibility_outlined,
                            onTap: _quickView,
                          ),
                        ),
                      ),
                      if (p.discountPct > 0)
                        Positioned(
                          left: 12,
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${p.discountPct}% OFF',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Details
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                p.vendor,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: SfColors.goldText,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.location_on_outlined,
                              size: 12,
                              color: SfColors.inkSoft,
                            ),
                            Text(
                              p.city,
                              style: const TextStyle(
                                fontSize: 11,
                                color: SfColors.inkSoft,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _quickView,
                            child: Text(
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: SfColors.ink,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${p.purity} · ${p.weight.toStringAsFixed(1)} g',
                          style: const TextStyle(
                            fontSize: 12,
                            color: SfColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _Stars(p.rating, p.reviews),
                        const SizedBox(height: 10),
                        _PriceRow(p),
                        const Spacer(),
                        const SizedBox(height: 14),
                        if (qty == 0)
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: SfColors.burgundy,
                              ),
                              onPressed: () =>
                                  _addToCart(context, p, widget.onNav),
                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 16,
                                color: SfColors.gold,
                              ),
                              label: const Text('Add to Cart'),
                            ),
                          )
                        else
                          Row(
                            children: [
                              _QtyStepper(
                                qty: qty,
                                onChanged: (q) => _shop.setQty(p.id, q),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: SizedBox(
                                  height: 42,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: SfColors.burgundy,
                                      side: const BorderSide(
                                        color: SfColors.burgundy,
                                      ),
                                    ),
                                    onPressed: () =>
                                        widget.onNav(SitePage.cart),
                                    child: const Text('Go to Cart'),
                                  ),
                                ),
                              ),
                            ],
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
}

/// Product grid that keeps every card in a row the same height.
class _ProductGrid extends StatelessWidget {
  final List<ShopProduct> items;
  final ValueChanged<SitePage> onNav;
  const _ProductGrid(this.items, {required this.onNav});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => _CardGrid(
        cols: _productCols(c.maxWidth),
        count: items.length,
        builder: (context, i) => _ProductCard(items[i], onNav: onNav),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// QUICK VIEW
// ---------------------------------------------------------------------------
class _QuickView extends StatefulWidget {
  final ShopProduct p;
  final ValueChanged<SitePage> onNav;
  const _QuickView(this.p, {required this.onNav});

  @override
  State<_QuickView> createState() => _QuickViewState();
}

class _QuickViewState extends State<_QuickView> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: AspectRatio(aspectRatio: 1, child: _ProductImage(p.image)),
    );
    final details = ListenableBuilder(
      listenable: _shop,
      builder: (context, _) {
        final wished = _shop.isWished(p.id);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${p.vendor} · ${p.city}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: SfColors.goldText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              p.name,
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: SfColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            _Stars(p.rating, p.reviews),
            const SizedBox(height: 12),
            _PriceRow(p, size: 22),
            const Text(
              'Inclusive of making charges · GST extra',
              style: TextStyle(fontSize: 11, color: SfColors.inkSoft),
            ),
            const SizedBox(height: 14),
            Text(
              p.description,
              style: const TextStyle(height: 1.5, color: Color(0xFF57534E)),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in [
                  p.purity,
                  '${p.weight.toStringAsFixed(1)} g',
                  'BIS Hallmarked',
                  'Free insured delivery',
                ])
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: SfColors.goldTint,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: SfColors.line),
                    ),
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _QtyStepper(
                  qty: _qty,
                  onChanged: (q) => setState(() => _qty = q.clamp(1, 10)),
                ),
                const SizedBox(width: 10),
                _RoundIcon(
                  tooltip: wished ? 'Remove from wishlist' : 'Add to wishlist',
                  icon: wished
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: wished ? SfColors.mutedRed : SfColors.burgundy,
                  onTap: () => _shop.toggleWishlist(p.id),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: SfColors.burgundy,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _addToCart(context, p, widget.onNav, _qty);
                      },
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 16,
                        color: SfColors.gold,
                      ),
                      label: const Text('Add to Cart'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: SfColors.gold,
                        foregroundColor: SfColors.burgundyDark,
                      ),
                      onPressed: () {
                        _shop.addToCart(p.id, _qty);
                        Navigator.pop(context);
                        widget.onNav(SitePage.cart);
                      },
                      child: const Text('Buy Now'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    return Dialog(
      backgroundColor: SfColors.surface,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: image),
                        const SizedBox(width: 24),
                        Expanded(child: details),
                      ],
                    )
                  : Column(
                      children: [image, const SizedBox(height: 18), details],
                    ),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// SHOP SECTION (filters + grid). Used on /shop and (limited) on Home.
// ---------------------------------------------------------------------------
class _ShopSection extends StatefulWidget {
  final bool isWide;
  final ValueChanged<SitePage> onNav;

  /// When set, shows only the first [limit] products with a "View all"
  /// button instead of the filter bar (Home page teaser).
  final int? limit;
  const _ShopSection({required this.isWide, required this.onNav, this.limit});

  @override
  State<_ShopSection> createState() => _ShopSectionState();
}

enum _Sort {
  popular('Popularity'),
  priceLow('Price: Low to High'),
  priceHigh('Price: High to Low'),
  rating('Top Rated');

  final String label;
  const _Sort(this.label);
}

class _ShopSectionState extends State<_ShopSection> {
  String _cat = 'All';
  String _query = '';
  _Sort _sort = _Sort.popular;

  List<ShopProduct> get _items {
    final q = _query.trim().toLowerCase();
    final list = [
      for (final p in ShopStore.products)
        if ((_cat == 'All' || p.category == _cat) &&
            (q.isEmpty ||
                p.name.toLowerCase().contains(q) ||
                p.vendor.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q)))
          p,
    ];
    switch (_sort) {
      case _Sort.popular:
        list.sort((a, b) => b.reviews.compareTo(a.reviews));
      case _Sort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _shop, builder: _content);

  Widget _content(BuildContext context, Widget? _) {
    final teaser = widget.limit != null;
    final items = teaser
        ? ShopStore.products.take(widget.limit!).toList()
        : _items;
    return _Section(
      color: SfColors.surface,
      isWide: widget.isWide,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (teaser)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Eyebrow('Shop jewellery'),
                      const SizedBox(height: 8),
                      _Heading(
                        'Trending on the marketplace',
                        isWide: widget.isWide,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => widget.onNav(SitePage.shop),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: const Text(
                    'View all',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            )
          else
            _filters(items.length),
          const SizedBox(height: 28),
          if (!_shop.loaded)
            const _ShopStatus()
          else if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Text(
                  'No jewellery found for this filter.',
                  style: TextStyle(color: SfColors.inkSoft),
                ),
              ),
            )
          else
            _ProductGrid(items, onNav: widget.onNav),
        ],
      ),
    );
  }

  Widget _filters(int count) {
    final search = SizedBox(
      width: widget.isWide ? 280 : double.infinity,
      height: 44,
      child: TextField(
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search jewellery, vendor…',
          hintStyle: const TextStyle(fontSize: 13, color: SfColors.inkSoft),
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          filled: true,
          fillColor: SfColors.ivory,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SfColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SfColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SfColors.gold),
          ),
        ),
      ),
    );
    final sort = Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: SfColors.ivory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SfColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<_Sort>(
          value: _sort,
          borderRadius: BorderRadius.circular(12),
          style: const TextStyle(fontSize: 13, color: SfColors.ink),
          items: [
            for (final s in _Sort.values)
              DropdownMenuItem(value: s, child: Text('Sort: ${s.label}')),
          ],
          onChanged: (s) => setState(() => _sort = s ?? _sort),
        ),
      ),
    );
    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in ShopStore.categories)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => setState(() => _cat = c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: _cat == c ? SfColors.burgundy : SfColors.ivory,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: _cat == c ? SfColors.burgundy : SfColors.line,
                  ),
                ),
                child: Text(
                  c,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _cat == c ? Colors.white : const Color(0xFF57534E),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    final countText = Text(
      '$count product${count == 1 ? '' : 's'}',
      style: const TextStyle(fontSize: 13, color: SfColors.inkSoft),
    );
    if (widget.isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: chips),
              const SizedBox(width: 16),
              search,
              const SizedBox(width: 10),
              sort,
            ],
          ),
          const SizedBox(height: 14),
          countText,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        search,
        const SizedBox(height: 12),
        chips,
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: countText),
            sort,
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// WISHLIST PAGE
// ---------------------------------------------------------------------------
class _WishlistSection extends StatelessWidget {
  final bool isWide;
  final ValueChanged<SitePage> onNav;
  const _WishlistSection({required this.isWide, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return _Section(
      color: SfColors.surface,
      isWide: isWide,
      child: ListenableBuilder(
        listenable: _shop,
        builder: (context, _) {
          if (!_shop.loaded) return const _ShopStatus();
          final items = _shop.wishlist;
          if (items.isEmpty) {
            return _EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your wishlist is empty',
              text: 'Tap the heart on any product to save it here.',
              onShop: () => onNav(SitePage.shop),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${items.length} saved item${items.length == 1 ? '' : 's'}',
                style: const TextStyle(color: SfColors.inkSoft),
              ),
              const SizedBox(height: 20),
              _ProductGrid(items, onNav: onNav),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final VoidCallback onShop;
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.text,
    required this.onShop,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: SfColors.goldTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: SfColors.goldDeep),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SfColors.inkSoft),
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: SfColors.burgundy,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
              onPressed: onShop,
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CART PAGE
// ---------------------------------------------------------------------------
class _CartSection extends StatelessWidget {
  final bool isWide;
  final ValueChanged<SitePage> onNav;
  const _CartSection({required this.isWide, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return _Section(
      color: SfColors.ivory,
      isWide: isWide,
      child: ListenableBuilder(
        listenable: _shop,
        builder: (context, _) {
          if (!_shop.loaded) return const _ShopStatus();
          final lines = _shop.cartLines;
          if (lines.isEmpty) {
            return _EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              text: 'Add some jewellery you love and it will show up here.',
              onShop: () => onNav(SitePage.shop),
            );
          }
          final list = Column(
            children: [
              for (final (p, qty) in lines) ...[
                _CartLine(p: p, qty: qty, isWide: isWide),
                const SizedBox(height: 14),
              ],
            ],
          );
          final summary = _OrderSummary(onNav: onNav);
          return isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: list),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: summary),
                  ],
                )
              : Column(children: [list, const SizedBox(height: 10), summary]);
        },
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  final ShopProduct p;
  final int qty;
  final bool isWide;
  const _CartLine({required this.p, required this.qty, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final size = isWide ? 110.0 : 84.0;
    return _SfCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: size,
              height: size,
              child: _ProductImage(p.image),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.vendor,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: SfColors.goldText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  p.name,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${p.purity} · ${p.weight.toStringAsFixed(1)} g',
                  style: const TextStyle(fontSize: 12, color: SfColors.inkSoft),
                ),
                const SizedBox(height: 8),
                _PriceRow(p, size: 15),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _QtyStepper(
                      qty: qty,
                      dense: true,
                      onChanged: (q) => _shop.setQty(p.id, q),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        _shop.saveForLater(p.id);
                        _toast(context, 'Moved to wishlist');
                      },
                      icon: const Icon(Icons.favorite_border_rounded, size: 16),
                      label: const Text('Save for later'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: SfColors.mutedRed,
                      ),
                      onPressed: () {
                        _shop.removeFromCart(p.id);
                        _toast(
                          context,
                          '${p.name} removed',
                          action: 'UNDO',
                          onAction: () => _shop.addToCart(p.id, qty),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Remove'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (isWide)
            Text(
              Fmt.money(p.price * qty),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final ValueChanged<SitePage> onNav;
  const _OrderSummary({required this.onNav});

  @override
  Widget build(BuildContext context) {
    Widget row(String k, String v, {bool bold = false, Color? color}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  k,
                  style: TextStyle(
                    color: bold ? SfColors.ink : SfColors.inkSoft,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                    fontSize: bold ? 16 : 14,
                  ),
                ),
              ),
              Text(
                v,
                style: TextStyle(
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  fontSize: bold ? 18 : 14,
                  color: color ?? SfColors.ink,
                ),
              ),
            ],
          ),
        );
    final remaining = ShopStore.freeShippingAbove - _shop.subtotal;
    return _SfCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order Summary',
            style: GoogleFonts.playfairDisplay(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          row('Items (${_shop.cartCount})', Fmt.money(_shop.subtotal)),
          if (_shop.savings > 0)
            row(
              'You save',
              '− ${Fmt.money(_shop.savings)}',
              color: SfColors.darkGreen,
            ),
          row(
            'GST (${ShopStore.gstPct.toStringAsFixed(0)}%)',
            Fmt.money(_shop.gst),
          ),
          row(
            'Shipping',
            _shop.shipping == 0 ? 'FREE' : Fmt.money(_shop.shipping),
            color: _shop.shipping == 0 ? SfColors.darkGreen : null,
          ),
          if (remaining > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Add ${Fmt.money(remaining)} more for free shipping',
                style: const TextStyle(fontSize: 12, color: SfColors.goldText),
              ),
            ),
          const Divider(height: 28, color: SfColors.line),
          row('Total', Fmt.money(_shop.total), bold: true),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: SfColors.burgundy),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => const _CheckoutDialog(),
              ),
              icon: const Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: SfColors.gold,
              ),
              label: const Text('Proceed to Checkout'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => onNav(SitePage.shop),
            child: const Text('Continue Shopping'),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: SfColors.darkGreen,
              ),
              SizedBox(width: 6),
              Flexible(
                child: Text(
                  '100% secure payments · BIS hallmarked',
                  style: TextStyle(fontSize: 11, color: SfColors.inkSoft),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// CHECKOUT (the order is saved; no online payment is taken yet)
// ---------------------------------------------------------------------------
class _CheckoutDialog extends StatefulWidget {
  const _CheckoutDialog();

  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final _form = GlobalKey<FormState>();
  String _pay = 'UPI';
  String? _orderId;
  String? _error;
  bool _busy = false;
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _address = TextEditingController();
  final _pin = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _mobile, _address, _pin]) {
      c.dispose();
    }
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, size: 20),
    filled: true,
    fillColor: SfColors.ivory,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: SfColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: SfColors.line),
    ),
  );

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _place() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await _shop.checkout({
        'name': _name.text,
        'mobile': _mobile.text,
        'address': _address.text,
        'pin': _pin.text,
        'paymentMethod': _pay,
      });
      if (mounted) setState(() => _orderId = id);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: SfColors.surface,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: _orderId != null ? _success() : _formBody(),
        ),
      ),
    );
  }

  Widget _success() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: const BoxDecoration(
          color: Color(0xFFE7F6EF),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 40,
          color: SfColors.darkGreen,
        ),
      ),
      const SizedBox(height: 16),
      Text(
        'Order placed!',
        style: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        'Order ID $_orderId · The vendor will confirm shortly.'
        '${_pay == 'Cash on Delivery' ? '' : ' Payment ($_pay) will be collected on confirmation.'}',
        textAlign: TextAlign.center,
        style: const TextStyle(color: SfColors.inkSoft),
      ),
      const SizedBox(height: 20),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: SfColors.burgundy),
        onPressed: () => Navigator.pop(context),
        child: const Text('Done'),
      ),
    ],
  );

  Widget _formBody() => Form(
    key: _form,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Checkout',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _name,
          decoration: _dec('Full name', Icons.person_outline),
          validator: _required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _mobile,
          decoration: _dec('Mobile number', Icons.phone_outlined),
          keyboardType: TextInputType.phone,
          validator: (v) =>
              RegExp(r'^\d{10}$').hasMatch((v ?? '').replaceAll(' ', ''))
              ? null
              : 'Enter a 10-digit mobile number',
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _address,
          decoration: _dec('Delivery address', Icons.home_outlined),
          maxLines: 2,
          validator: _required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _pin,
          decoration: _dec('PIN code', Icons.pin_drop_outlined),
          keyboardType: TextInputType.number,
          validator: (v) => RegExp(r'^\d{6}$').hasMatch(v ?? '')
              ? null
              : 'Enter a 6-digit PIN code',
        ),
        const SizedBox(height: 16),
        const Text(
          'Payment method',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final m in ['UPI', 'Card', 'Net Banking', 'Cash on Delivery'])
              ChoiceChip(
                label: Text(m),
                selected: _pay == m,
                selectedColor: SfColors.burgundy,
                labelStyle: TextStyle(
                  color: _pay == m ? Colors.white : SfColors.ink,
                  fontSize: 12,
                ),
                showCheckmark: false,
                onSelected: (_) => setState(() => _pay = m),
              ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              _error!,
              style: const TextStyle(color: SfColors.mutedRed),
            ),
          ),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: SfColors.burgundy),
            onPressed: _busy ? null : _place,
            child: Text(
              _busy
                  ? 'Placing order…'
                  : 'Place Order · ${Fmt.money(_shop.total)}',
            ),
          ),
        ),
      ],
    ),
  );
}
