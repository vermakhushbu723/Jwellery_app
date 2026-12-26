import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/api_view.dart';
import '../core/widgets/feature_page.dart';
import '../data/session_store.dart';
import '../theme/app_colors.dart';
import 'shell_scope.dart';

// Vendor dashboard pages
import '../features/vendor_dashboard/vendor_dashboard_screen.dart';
import '../features/billing_software/billing_screen.dart';
import '../features/vendor_dashboard/inventory_screen.dart';
import '../features/vendor_dashboard/products_screen.dart';
import '../features/vendor_dashboard/customers_screen.dart';
import '../features/vendor_dashboard/vendor_network_screen.dart';
import '../features/marketplace/marketplace_screen.dart';
import '../features/vendor_dashboard/orders_screen.dart';
import '../features/vendor_dashboard/payments_screen.dart';
import '../features/vendor_dashboard/cheques_screen.dart';
import '../features/vendor_dashboard/daily_rate_screen.dart';
import '../features/vendor_dashboard/barcode_screen.dart';
import '../features/vendor_dashboard/reports_screen.dart';
import '../features/vendor_dashboard/campaigns_screen.dart';
import '../features/website_builder/website_builder_screen.dart';
import '../features/vendor_dashboard/domain_hosting_screen.dart';
import '../features/vendor_dashboard/subscription_screen.dart';
import '../features/vendor_dashboard/staff_roles_screen.dart';
import '../features/vendor_dashboard/notifications_screen.dart';
import '../features/vendor_dashboard/business_profile_screen.dart';
import '../features/vendor_dashboard/settings_screen.dart';

// Admin dashboard pages
import '../features/admin_dashboard/admin_dashboard_screen.dart';
import '../features/admin_dashboard/vendor_management_screen.dart';
import '../features/admin_dashboard/kyc_review_screen.dart';
import '../features/admin_dashboard/plans_screen.dart';
import '../features/admin_dashboard/categories_screen.dart';
import '../features/admin_dashboard/commission_screen.dart';
import '../features/admin_dashboard/platform_orders_screen.dart';
import '../features/admin_dashboard/ad_management_screen.dart';
import '../features/admin_dashboard/service_catalogue_screen.dart';
import '../features/admin_dashboard/revenue_reports_screen.dart';
import '../features/admin_dashboard/roles_permissions_screen.dart';
import '../features/admin_dashboard/support_tickets_screen.dart';
import '../features/admin_dashboard/announcements_screen.dart';
import '../features/admin_dashboard/audit_logs_screen.dart';
import '../features/admin_dashboard/platform_settings_screen.dart';

/// A single navigable menu entry.
class NavEntry {
  final String label;
  final IconData icon;
  final Widget page;
  const NavEntry(this.label, this.icon, this.page);
}

/// A labelled group of entries in the sidebar.
class NavGroup {
  final String title;
  final List<NavEntry> entries;
  const NavGroup(this.title, this.entries);
}

/// Which top-level app is active.
enum AppArea { vendor, admin }

/// Full vendor-app menu (grouped).
const List<NavGroup> kVendorGroups = [
  NavGroup('Overview', [
    NavEntry('Dashboard', Icons.dashboard_rounded, VendorDashboardScreen()),
    NavEntry(
      'Notifications',
      Icons.notifications_rounded,
      NotificationsScreen(),
    ),
  ]),
  NavGroup('Sales & Billing', [
    NavEntry('Billing / POS', Icons.receipt_long_rounded, BillingScreen()),
    NavEntry('Customers', Icons.groups_rounded, CustomersScreen()),
    NavEntry('Payments & Dues', Icons.payments_rounded, PaymentsScreen()),
    NavEntry('Cheques', Icons.account_balance_wallet_rounded, ChequesScreen()),
    NavEntry('Barcode', Icons.qr_code_2_rounded, BarcodeScreen()),
    NavEntry('Daily Rate', Icons.price_change_rounded, DailyRateScreen()),
  ]),
  NavGroup('Stock & Catalogue', [
    NavEntry('Inventory', Icons.inventory_2_rounded, InventoryScreen()),
    NavEntry('Products', Icons.category_rounded, ProductsScreen()),
  ]),
  NavGroup('Network & Trade', [
    NavEntry('Vendor Network', Icons.hub_rounded, VendorNetworkScreen()),
    NavEntry('Marketplace', Icons.storefront_rounded, MarketplaceScreen()),
    NavEntry('Orders', Icons.shopping_cart_checkout_rounded, OrdersScreen()),
  ]),
  NavGroup('Reports', [
    NavEntry('Reports & Accounts', Icons.bar_chart_rounded, ReportsScreen()),
  ]),
  NavGroup('Growth & Web', [
    NavEntry('Campaigns', Icons.campaign_rounded, CampaignsScreen()),
    NavEntry('Website Builder', Icons.language_rounded, WebsiteBuilderScreen()),
    NavEntry('Domain & Hosting', Icons.dns_rounded, DomainHostingScreen()),
  ]),
  NavGroup('Account', [
    NavEntry(
      'Subscription',
      Icons.card_membership_rounded,
      SubscriptionScreen(),
    ),
    NavEntry('Staff & Roles', Icons.badge_rounded, StaffRolesScreen()),
    NavEntry(
      'Business Profile & KYC',
      Icons.verified_user_rounded,
      BusinessProfileScreen(),
    ),
    NavEntry('Settings', Icons.settings_rounded, SettingsScreen()),
  ]),
];

/// Full admin-app menu (grouped).
const List<NavGroup> kAdminGroups = [
  NavGroup('Overview', [
    NavEntry('Dashboard', Icons.dashboard_rounded, AdminDashboardScreen()),
    NavEntry('Orders & GMV', Icons.insights_rounded, PlatformOrdersScreen()),
  ]),
  NavGroup('Vendors', [
    NavEntry(
      'Vendor Management',
      Icons.store_mall_directory_rounded,
      VendorManagementScreen(),
    ),
    NavEntry('KYC Review', Icons.fact_check_rounded, KycReviewScreen()),
    NavEntry(
      'Business Categories',
      Icons.account_tree_rounded,
      CategoriesScreen(),
    ),
  ]),
  NavGroup('Monetisation', [
    NavEntry('Subscription Plans', Icons.sell_rounded, PlansScreen()),
    NavEntry(
      'Commission & Settlements',
      Icons.percent_rounded,
      CommissionScreen(),
    ),
    NavEntry(
      'Revenue Reports',
      Icons.query_stats_rounded,
      RevenueReportsScreen(),
    ),
  ]),
  NavGroup('Services', [
    NavEntry(
      'Advertising Management',
      Icons.campaign_rounded,
      AdManagementScreen(),
    ),
    NavEntry(
      'Service Catalogue',
      Icons.inventory_rounded,
      ServiceCatalogueScreen(),
    ),
  ]),
  NavGroup('Platform', [
    NavEntry(
      'Roles & Permissions',
      Icons.admin_panel_settings_rounded,
      RolesPermissionsScreen(),
    ),
    NavEntry(
      'Support Tickets',
      Icons.support_agent_rounded,
      SupportTicketsScreen(),
    ),
    NavEntry('Announcements', Icons.campaign_outlined, AnnouncementsScreen()),
    NavEntry('Audit Logs', Icons.history_rounded, AuditLogsScreen()),
    NavEntry('Platform Settings', Icons.tune_rounded, PlatformSettingsScreen()),
  ]),
];

/// Responsive application shell with a complete grouped sidebar and an
/// app-area switch (Vendor / Admin).
class AppShell extends StatefulWidget {
  final AppArea area;
  const AppShell({super.key, required this.area});

  @override
  State<AppShell> createState() => _AppShellState();
}

/// A bottom-navigation shortcut pointing at a (group, entry) in the menu.
class NavShortcut {
  final int group;
  final int entry;
  final IconData icon;
  final String label;
  const NavShortcut(this.group, this.entry, this.icon, this.label);
}

/// Bottom-bar shortcuts for the mobile app layout, per area.
const List<NavShortcut> kVendorShortcuts = [
  NavShortcut(0, 0, Icons.dashboard_rounded, 'Home'),
  NavShortcut(1, 0, Icons.receipt_long_rounded, 'Billing'),
  NavShortcut(3, 1, Icons.storefront_rounded, 'Market'),
  NavShortcut(5, 1, Icons.language_rounded, 'Website'),
];

const List<NavShortcut> kAdminShortcuts = [
  NavShortcut(0, 0, Icons.dashboard_rounded, 'Home'),
  NavShortcut(1, 0, Icons.store_mall_directory_rounded, 'Vendors'),
  NavShortcut(1, 1, Icons.fact_check_rounded, 'KYC'),
  NavShortcut(2, 2, Icons.query_stats_rounded, 'Revenue'),
];

class _AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AppArea _area = widget.area;
  int _group = 0;
  int _entry = 0;

  List<NavGroup> get _groups =>
      _area == AppArea.vendor ? kVendorGroups : kAdminGroups;

  List<NavShortcut> get _shortcuts =>
      _area == AppArea.vendor ? kVendorShortcuts : kAdminShortcuts;

  NavEntry get _current => _groups[_group].entries[_entry];

  void _select(int g, int e) => setState(() {
    _group = g;
    _entry = e;
  });

  SessionStore get _session =>
      _area == AppArea.vendor ? SessionStore.vendor : SessionStore.admin;

  @override
  void initState() {
    super.initState();
    _session.addListener(_onSession);
  }

  @override
  void dispose() {
    _session.removeListener(_onSession);
    super.dispose();
  }

  /// Signed out, by the user or because the server ended the session.
  void _onSession() {
    if (!mounted) return;
    if (_session.signedIn) return setState(() {});
    Navigator.of(context).popUntil((r) => r.isFirst);
    if (_area == AppArea.admin) GoRouter.maybeOf(context)?.go('/admin');
  }

  void _logout() => _session.clear();

  /// Opens a menu page by its label (dashboard shortcuts, search, bell).
  void _open(String label) {
    for (final (g, group) in _groups.indexed) {
      final e = group.entries.indexWhere((x) => x.label == label);
      if (e != -1) return _select(g, e);
    }
  }

  void _openAlerts() =>
      _open(_area == AppArea.vendor ? 'Notifications' : 'Support Tickets');

  @override
  Widget build(BuildContext context) => ShellScope(
    onOpen: _open,
    child: Builder(builder: _layout),
  );

  Widget _layout(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 980;

    final sidebar = _SidebarContent(
      area: _area,
      session: _session,
      groups: _groups,
      selectedGroup: _group,
      selectedEntry: _entry,
      onLogout: _logout,
      onSelect: _select,
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 272,
              child: Container(color: AppColors.burgundy, child: sidebar),
            ),
            Expanded(
              child: Column(
                children: [
                  _TopBar(
                    title: _current.label,
                    onAlerts: _openAlerts,
                    onOpen: _open,
                    searchPath: _area == AppArea.vendor
                        ? '/vendor/search'
                        : null,
                  ),
                  Expanded(
                    child: Container(
                      color: AppColors.ivory,
                      child: _current.page,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // ---- Mobile / app-style layout ----
    // Which bottom-nav item (if any) matches the current page; else "More".
    int selectedBottom = _shortcuts.indexWhere(
      (s) => s.group == _group && s.entry == _entry,
    );
    if (selectedBottom < 0) selectedBottom = _shortcuts.length; // the More tab

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          _current.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        backgroundColor: AppColors.burgundy,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _openAlerts,
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12, left: 4),
            child: CircleAvatar(
              radius: 15,
              backgroundColor: AppColors.goldSoft,
              child: Icon(
                Icons.person,
                color: AppColors.burgundyDark,
                size: 18,
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppColors.burgundy,
        width: 300,
        child: _SidebarContent(
          area: _area,
          session: _session,
          groups: _groups,
          selectedGroup: _group,
          selectedEntry: _entry,
          onLogout: _logout,
          onSelect: (g, e) {
            _select(g, e);
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(child: _current.page),
      bottomNavigationBar: NavigationBar(
        height: 64,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.gold.withValues(alpha: 0.25),
        selectedIndex: selectedBottom,
        onDestinationSelected: (i) {
          if (i == _shortcuts.length) {
            _scaffoldKey.currentState?.openDrawer(); // More
          } else {
            final s = _shortcuts[i];
            _select(s.group, s.entry);
          }
        },
        destinations: [
          for (final s in _shortcuts)
            NavigationDestination(icon: Icon(s.icon), label: s.label),
          const NavigationDestination(
            icon: Icon(Icons.menu_rounded),
            label: 'More',
          ),
        ],
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  final AppArea area;
  final SessionStore session;
  final List<NavGroup> groups;
  final int selectedGroup;
  final int selectedEntry;
  final VoidCallback onLogout;
  final void Function(int group, int entry) onSelect;

  const _SidebarContent({
    required this.area,
    required this.session,
    required this.groups,
    required this.selectedGroup,
    required this.selectedEntry,
    required this.onLogout,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.diamond_rounded,
                    color: AppColors.burgundyDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Jewel Platform',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Current workspace label (Vendor / Admin are separate apps now)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    area == AppArea.vendor
                        ? Icons.storefront_rounded
                        : Icons.admin_panel_settings_rounded,
                    color: AppColors.goldSoft,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      area == AppArea.vendor
                          ? 'Vendor Workspace'
                          : 'Admin Console',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                for (int g = 0; g < groups.length; g++) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
                    child: Text(
                      groups[g].title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  for (int e = 0; e < groups[g].entries.length; e++)
                    _NavItem(
                      entry: groups[g].entries[e],
                      selected: g == selectedGroup && e == selectedEntry,
                      onTap: () => onSelect(g, e),
                    ),
                ],
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.goldSoft,
                  radius: 16,
                  child: Text(
                    session.initials,
                    style: const TextStyle(
                      color: AppColors.burgundyDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        area == AppArea.vendor
                            ? session.businessName
                            : 'Super Admin',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Log out',
                  onPressed: onLogout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final NavEntry entry;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  entry.icon,
                  size: 19,
                  color: selected ? AppColors.gold : Colors.white70,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    entry.label,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white70,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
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

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onAlerts;
  final void Function(String label) onOpen;

  /// Search API of this area; the box is hidden when there is none.
  final String? searchPath;
  const _TopBar({
    required this.title,
    required this.onAlerts,
    required this.onOpen,
    this.searchPath,
  });

  void _search(BuildContext context, String query) {
    if (query.trim().isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Results for “${query.trim()}”'),
        content: SizedBox(
          width: 460,
          height: 400,
          child: ApiView(
            path: '$searchPath?q=${Uri.encodeQueryComponent(query.trim())}',
            builder: (context, data, _) => SingleChildScrollView(
              child: RecordList(
                title: 'Matches',
                emptyText: 'Nothing found.',
                rows: [
                  for (final r in data['items'] as List)
                    RecordRow(
                      r['title'],
                      '${r['page']} · ${r['subtitle']}',
                      icon: Icons.search_rounded,
                      onTap: () {
                        Navigator.pop(context);
                        onOpen(r['page']);
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: AppColors.ivory,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 22),
          ),
          const Spacer(),
          if (searchPath != null)
            SizedBox(
              width: 280,
              child: TextField(
                onSubmitted: (q) => _search(context, q),
                decoration: InputDecoration(
                  hintText: 'Search customers, SKU, vendors…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 16),
          IconButton(
            onPressed: onAlerts,
            icon: const Icon(Icons.notifications_none_rounded),
            color: AppColors.ink,
          ),
          const SizedBox(width: 6),
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.beige,
            child: Icon(Icons.person, color: AppColors.burgundy, size: 20),
          ),
        ],
      ),
    );
  }
}
