import 'package:flutter/material.dart';
import 'navigation_logger.dart';

/// A custom [NavigatorObserver] to track navigation events and screen analytics.
class AppRouterObserver extends RouteObserver<ModalRoute<dynamic>> {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      NavigationLogger.log(
        'Did Push',
        'New: ${route.settings.name} | Prev: ${previousRoute?.settings.name}',
        emoji: '➡️',
      );
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PageRoute) {
      NavigationLogger.log(
        'Did Pop',
        'Popped: ${route.settings.name} | New Top: ${previousRoute?.settings.name}',
        emoji: '⬅️',
      );
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      NavigationLogger.log(
        'Did Replace',
        'New: ${newRoute.settings.name} | Replaced: ${oldRoute?.settings.name}',
        emoji: '🔄',
      );
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    NavigationLogger.log(
      'Did Remove',
      'Removed: ${route.settings.name}',
      emoji: '❌',
    );
  }
}
