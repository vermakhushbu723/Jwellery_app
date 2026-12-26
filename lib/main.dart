import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';

import 'features/company/company_profile_screen.dart';
import 'data/session_store.dart';
import 'features/admin_dashboard/admin_login_screen.dart';
import 'features/website_builder/published_site_screen.dart';
import 'shell/app_shell.dart';
import 'theme/app_theme.dart';

void main() {
  usePathUrlStrategy(); // clean URLs: /admin instead of /#/admin
  runApp(const JewelPlatformApp());
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    // Public website — one page per navbar menu.
    for (final p in SitePage.values)
      GoRoute(
        path: p.path,
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: CompanyProfileScreen(page: p),
        ),
      ),
    // Published vendor websites.
    GoRoute(
      path: '/site/:slug',
      builder: (context, state) =>
          PublicSiteScreen(slug: state.pathParameters['slug']!),
    ),
    // Owner-only admin area — not linked from the public site.
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    GoRoute(
      path: '/admin/console',
      redirect: (context, state) async {
        await SessionStore.admin.load();
        return SessionStore.admin.signedIn ? null : '/admin';
      },
      builder: (context, state) => const AppShell(area: AppArea.admin),
    ),
  ],
);

class JewelPlatformApp extends StatelessWidget {
  const JewelPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Jewel Platform',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: _router,
    );
  }
}
