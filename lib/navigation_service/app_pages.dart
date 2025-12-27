
import 'package:gt_navigation/navigation_service/app_screens.dart';

import 'app_routes.dart';

/// Centralized list of all application routes.
class AppPages {
  static final List<AppRoute> all = [
    // --- Core Routes ---
    AppRoute(
      path: Routes.home,
      builder: (context, args) => const HomeScreen(),
      transition: const AppTransition(type: AppTransitionType.fade),
    ),
    AppRoute(
      path: Routes.detail,
      builder: (context, args) => DetailScreen(args: args),
      transition: const AppTransition(
        type: AppTransitionType.slide,
        direction: AppTransitionDirection.bottomToTop,
      ),
    ),
    AppRoute(
      path: Routes.settings,
      builder: (context, args) => const SettingsScreen(),
      middlewares: [AuthGuardMiddleware()],
      transition: const AppTransition(type: AppTransitionType.cupertino),
    ),
    AppRoute(
      path: Routes.login,
      builder: (context, args) => const LoginScreen(),
      transition: const AppTransition(type: AppTransitionType.material),
    ),

    // --- Showcase Demos ---
    AppRoute(
      path: Routes.tabs,
      builder: (context, args) => const TabsScreen(),
      transition: const AppTransition(type: AppTransitionType.fade),
    ),
    AppRoute(
      path: Routes.transitions,
      builder: (context, args) => const TransitionDemoScreen(),
      transition: const AppTransition(type: AppTransitionType.rotation),
    ),
    
  ];
}
