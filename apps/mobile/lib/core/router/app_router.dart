import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/splash_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/household/presentation/bind_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/orders/presentation/order_create_page.dart';
import '../../features/orders/presentation/order_detail_page.dart';
import '../../features/rules/presentation/rule_detail_page.dart';
import '../../features/rules/presentation/rules_page.dart';
import '../../features/settings/presentation/tokens_page.dart';
import '../../features/templates/presentation/templates_page.dart';
import '../../features/wallet/presentation/wallet_page.dart';
import 'app_flow.dart';
import 'main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ValueNotifier<AppFlow>(ref.read(appFlowProvider));
  ref.listen<AppFlow>(appFlowProvider, (previous, next) {
    if (previous != next) {
      refreshNotifier.value = next;
    }
  });

  final router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final flow = ref.read(appFlowProvider);
      final location = state.matchedLocation;
      switch (flow) {
        case AppFlow.bootstrapping:
        case AppFlow.authFailed:
        case AppFlow.syncFailed:
          return location == '/splash' ? null : '/splash';
        case AppFlow.unauthenticated:
          return location == '/login' ? null : '/login';
        case AppFlow.noHousehold:
          return location == '/bind' ? null : '/bind';
        case AppFlow.ready:
          if (location == '/splash' ||
              location == '/login' ||
              location == '/bind') {
            return '/home';
          }
          return null;
      }
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/bind',
        builder: (context, state) => const BindPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/templates',
                builder: (context, state) => const TemplatesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/rules',
                builder: (context, state) => const RulesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => const WalletPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/orders/new',
        builder: (context, state) => OrderCreatePage(
          initialTemplateId: state.uri.queryParameters['templateId'],
        ),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (context, state) => OrderDetailPage(
          orderId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/rules/:id',
        builder: (context, state) => RuleDetailPage(
          ruleId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/settings/tokens',
        builder: (context, state) => const TokensPage(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refreshNotifier.dispose();
  });
  return router;
});