import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'navigation_logger.dart';
import 'app_router_observer.dart';
import 'route_constants.dart';

export 'navigation_logger.dart';
export 'app_router_observer.dart';
export 'route_constants.dart';

// --- Configuration Models ---

/// Defines arguments passed during navigation.
class AppRouteArguments {
  final Object? data;
  final Map<String, dynamic> queryParameters;
  final Map<String, String> pathParameters;

  const AppRouteArguments({
    this.data,
    this.queryParameters = const {},
    this.pathParameters = const {},
  });

  // Helper to merge all arguments into a single map for convenience
  Map<String, dynamic> toMap() => {
    if (data != null) 'data': data,
    ...queryParameters,
    ...pathParameters,
  };

  // --- Typed Getters ---

  String? getString(String key) {
    if (pathParameters.containsKey(key)) {
      return pathParameters[key];
    }
    if (queryParameters.containsKey(key)) {
      return queryParameters[key]?.toString();
    }
    if (data is Map && (data as Map).containsKey(key)) {
      return (data as Map)[key]?.toString();
    }
    return null;
  }

  int? getInt(String key) {
    final val = getString(key);
    if (val == null) return null;
    return int.tryParse(val);
  }

  double? getDouble(String key) {
    final val = getString(key);
    if (val == null) return null;
    return double.tryParse(val);
  }

  bool? getBool(String key) {
    final val = getString(key);
    if (val == null) return null;
    return val.toLowerCase() == 'true';
  }
}

/// Navigation transition types
enum AppTransitionType {
  material,
  cupertino,
  fade,
  slide,
  scale,
  rotation,
  none,
}

/// Navigation mode for clearing stack
enum NavigationModes {
  push,
  pushReplacement,
  pushAndRemoveUntil,
  pushAndRemoveAll,
}

/// Defines the transition animation for a route.
class AppTransition {
  final Duration duration;
  final AppTransitionType type;
  final AppTransitionDirection direction;

  const AppTransition({
    this.duration = const Duration(milliseconds: 300),
    this.type = AppTransitionType.material,
    this.direction = AppTransitionDirection.rightToLeft,
  });
}

enum AppTransitionDirection {
  leftToRight,
  rightToLeft,
  topToBottom,
  bottomToTop,
}

/// Defines a single route in the application.
class AppRoute {
  final String path;
  final Widget Function(BuildContext context, AppRouteArguments? args) builder;
  final List<AppMiddleware>? middlewares;
  final AppTransition? transition;
  final String? restorationId; // For state restoration

  // Internal regex for matching
  late final RegExp _pathRegex;
  late final List<String> _pathParameterNames;

  AppRoute({
    required this.path,
    required this.builder,
    this.middlewares,
    this.transition,
    this.restorationId,
  }) {
    _parsePath();
  }

  void _parsePath() {
    // Convert /user/:id to regex ^/user/([^/]+)$
    final parameterRegex = RegExp(r':(\w+)');
    _pathParameterNames = parameterRegex
        .allMatches(path)
        .map((m) => m.group(1)!)
        .toList();

    String regexString =
        '^${path.replaceAllMapped(parameterRegex, (match) {
          return r'([^/]+)';
        })}\$';

    // Handle optional trailing slash
    if (!regexString.endsWith('/\$')) {
      regexString = regexString.replaceAll(r'$', r'/?$');
    }

    _pathRegex = RegExp(regexString);
  }

  bool matches(String uriPath) {
    return _pathRegex.hasMatch(uriPath);
  }

  Map<String, String> extractParameters(String uriPath) {
    final match = _pathRegex.firstMatch(uriPath);
    if (match == null) return {};

    final params = <String, String>{};
    for (int i = 0; i < _pathParameterNames.length; i++) {
      if (i + 1 <= match.groupCount) {
        params[_pathParameterNames[i]] = match.group(i + 1) ?? '';
      }
    }
    return params;
  }
}

// --- Middleware ---

/// Abstract class for defining navigation middleware.
abstract class AppMiddleware {
  /// Called before navigating to a route.
  /// Return true to continue navigation, false to block and redirect.
  Future<bool> canNavigate(
    BuildContext context,
    String route,
    AppRouteArguments? args,
  );

  /// The route to redirect to if [canNavigate] returns false.
  String? getRedirectRoute();
}

/// Example implementation of an Auth Middleware.
class AuthMiddleware extends AppMiddleware {
  final Future<bool> Function() isAuthenticated;
  final String redirectRoute;

  AuthMiddleware({
    required this.isAuthenticated,
    this.redirectRoute = '/login',
  });

  @override
  Future<bool> canNavigate(
    BuildContext context,
    String route,
    AppRouteArguments? args,
  ) async {
    final isAuth = await isAuthenticated();
    NavigationLogger.log(
      'Auth Check',
      'Route: $route | Authenticated: $isAuth',
      emoji: isAuth ? '✅' : '❌',
    );
    return isAuth;
  }

  @override
  String? getRedirectRoute() => redirectRoute;
}

// --- Deep Link Configuration ---

class DeepLinkConfig {
  final String scheme;
  final String host;
  // pathMapping is no longer strictly needed if routes match directly,
  // but can be used for aliases or legacy support.
  final Map<String, String>? pathMapping;

  const DeepLinkConfig({
    required this.scheme,
    required this.host,
    this.pathMapping,
  });
}

// --- Nested Navigation Helper ---

/// A widget to facilitate nested navigation (e.g., inside a TabBar).
class NestedNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final String initialRoute;
  final RouteFactory onGenerateRoute;
  final List<NavigatorObserver> observers;

  const NestedNavigator({
    super.key,
    required this.navigatorKey,
    required this.initialRoute,
    required this.onGenerateRoute,
    this.observers = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      initialRoute: initialRoute,
      onGenerateRoute: onGenerateRoute,
      observers: observers,
    );
  }
}

// --- Core Router Implementation ---

class AppRouter {
  // Singleton pattern
  static final AppRouter _instance = AppRouter._internal();
  factory AppRouter() => _instance;
  AppRouter._internal();

  // --- Memory Management Constants ---
  static const int _maxStackSize = 50; // Prevent unbounded stack growth

  // --- Properties ---
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final List<AppRoute> _routes = [];
  final List<String> _navigationStack = [];
  DeepLinkConfig? _deepLinkConfig;
  AppTransition _defaultTransition = const AppTransition();

  // Observers
  final AppRouterObserver routeObserver = AppRouterObserver();

  // Getters
  BuildContext? get context => navigatorKey.currentContext;
  List<String> get navigationStack => List.unmodifiable(_navigationStack);
  int get stackSize => _navigationStack.length;

  // --- Initialization ---

  /// Initializes the router with a list of routes.
  /// Clears previous routes and stack to prevent memory leaks.
  void initialize({
    required List<AppRoute> routes,
    DeepLinkConfig? deepLinkConfig,
    AppTransition defaultTransition = const AppTransition(),
    bool enableLogging = true,
  }) {
    // Clear previous state to prevent memory leaks
    _routes.clear();
    _navigationStack.clear();

    _routes.addAll(routes);
    _deepLinkConfig = deepLinkConfig;
    _defaultTransition = defaultTransition;
    NavigationLogger.enable(enableLogging);

    NavigationLogger.log(
      'Navigation Handler',
      'Initialized with ${_routes.length} routes',
      emoji: '🚀',
    );
    NavigationLogger.log(
      'Registered Routes',
      _routes.map((r) => r.path).join(', '),
      emoji: '',
    );
  }

  // --- Memory Management ---

  /// Disposes resources and clears internal state.
  /// Call this when you need to reset the router (e.g., in tests).
  void dispose() {
    _routes.clear();
    _navigationStack.clear();
    _deepLinkConfig = null;
    NavigationLogger.log(
      'Router Disposed',
      'All routes and stack cleared',
      emoji: '🧹',
    );
  }

  /// Adds a route to the navigation stack with size limit.
  void _addToStack(String route) {
    _navigationStack.add(route);
    // Prevent unbounded growth by limiting stack size
    if (_navigationStack.length > _maxStackSize) {
      _navigationStack.removeAt(0); // Remove oldest entry
    }
  }

  /// Removes the last route from the stack safely.
  void _removeFromStack() {
    if (_navigationStack.isNotEmpty) {
      _navigationStack.removeLast();
    }
  }

  // --- Route Matching ---

  /// Finds a registered route that matches the given path.
  /// Returns the route and the extracted path parameters.
  ({AppRoute route, Map<String, String> params})? _matchRoute(String path) {
    for (final route in _routes) {
      if (route.matches(path)) {
        return (route: route, params: route.extractParameters(path));
      }
    }
    return null;
  }

  // --- Route Generation (for MaterialApp/CupertinoApp) ---

  Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');
    final path = uri.path;
    final queryParameters = uri.queryParameters;

    NavigationLogger.log(
      'Route Generation',
      'Path: $path, Query: $queryParameters',
      emoji: '⚙️',
    );

    final match = _matchRoute(path);

    if (match == null) {
      NavigationLogger.log(
        'Route Not Found',
        'Route "$path" not registered',
        emoji: '🚫',
      );
      return _errorRoute(path);
    }

    final route = match.route;
    final pathParameters = match.params;

    // 1. Prepare arguments
    final args = AppRouteArguments(
      data: settings.arguments,
      queryParameters: queryParameters,
      pathParameters: pathParameters,
    );

    // 2. Apply Middleware (synchronous check for initial route generation)
    // For simplicity and to avoid async issues in onGenerateRoute, we assume middleware
    // is primarily checked in the `navigateTo` method. However, a basic redirect
    // can be done here if the middleware is synchronous.
    // Since the user's middleware is async, we rely on `navigateTo` for full middleware logic.

    // 3. Build the page with transition
    final page = route.builder(navigatorKey.currentContext!, args);
    final transition = route.transition ?? _defaultTransition;

    // 4. Build and return the page route
    return _buildPageRoute<dynamic>(
      page: page,
      routeName: path,
      transition: transition,
      arguments: args,
      restorationId: route.restorationId,
    );
  }

  // --- Navigation Methods ---

  /// Navigates to a route with full control over the navigation stack.
  Future<T?> navigateTo<T>(
    String routePath, {
    AppRouteArguments? arguments,
    NavigationModes mode = NavigationModes.push,
    AppTransition? transition,
    bool Function(Route<dynamic>)? removeUntilPredicate,
  }) async {
    if (context == null) {
      NavigationLogger.log(
        'Navigation Error',
        'Navigator context is null',
        emoji: '🚫',
      );
      return null;
    }

    final match = _matchRoute(routePath);
    if (match == null) {
      NavigationLogger.log(
        'Route Not Found',
        'Route "$routePath" not registered',
        emoji: '🚫',
      );
      return null;
    }

    final route = match.route;
    final pathParams = match.params;

    // Merge arguments: passed args + extracted path params
    final passedArgs = arguments ?? const AppRouteArguments();
    final mergedArgs = AppRouteArguments(
      data: passedArgs.data,
      queryParameters: passedArgs.queryParameters,
      pathParameters: {...passedArgs.pathParameters, ...pathParams},
    );

    // Log navigation attempt
    NavigationLogger.log(
      'Navigation Request',
      'Route: $routePath | Mode: ${mode.name}',
      emoji: '🧭',
    );
    if (mergedArgs.toMap().isNotEmpty) {
      NavigationLogger.log(
        'Arguments',
        mergedArgs.toMap().toString(),
        emoji: '📦',
      );
    }

    // Check middlewares
    if (route.middlewares != null) {
      for (var middleware in route.middlewares!) {
        final canNavigate = await middleware.canNavigate(
          context!,
          routePath,
          mergedArgs,
        );
        if (!canNavigate) {
          final redirectRoute = middleware.getRedirectRoute();
          if (redirectRoute != null) {
            NavigationLogger.log(
              'Middleware Redirect',
              'From: $routePath | To: $redirectRoute',
              emoji: '🔄',
            );
            // Use pushReplacement to avoid adding the blocked route to the stack
            return navigateTo(
              redirectRoute,
              arguments: mergedArgs,
              mode: NavigationModes.pushReplacement,
            );
          }
          NavigationLogger.log(
            'Navigation Blocked',
            'By middleware on route: $routePath',
            emoji: '🚫',
          );
          return null;
        }
      }
    }

    // Build the page
    final page = route.builder(context!, mergedArgs);
    final effectiveTransition =
        transition ?? route.transition ?? _defaultTransition;

    final pageRoute = _buildPageRoute<T>(
      page: page,
      routeName: routePath,
      transition: effectiveTransition,
      arguments: mergedArgs,
      restorationId: route.restorationId,
    );

    // Perform navigation based on mode
    T? result;
    switch (mode) {
      case NavigationModes.push:
        _addToStack(routePath); // Use memory-safe method
        result = await Navigator.of(context!).push<T>(pageRoute);
        // Remove from stack when popped
        if (_navigationStack.isNotEmpty && _navigationStack.last == routePath) {
          _removeFromStack();
        }
        break;

      case NavigationModes.pushReplacement:
        _removeFromStack(); // Remove current route
        _addToStack(routePath); // Add new route with size limit
        result = await Navigator.of(
          context!,
        ).pushReplacement<T, dynamic>(pageRoute);
        break;

      case NavigationModes.pushAndRemoveUntil:
        // Clear stack and add new route
        _navigationStack.clear();
        _addToStack(routePath); // Use memory-safe method
        result = await Navigator.of(context!).pushAndRemoveUntil<T>(
          pageRoute,
          removeUntilPredicate ?? (route) => false,
        );
        break;

      case NavigationModes.pushAndRemoveAll:
        _navigationStack.clear();
        _addToStack(routePath); // Use memory-safe method
        result = await Navigator.of(
          context!,
        ).pushAndRemoveUntil<T>(pageRoute, (route) => false);
        break;
    }

    NavigationLogger.log(
      'Navigation Complete',
      'Route: $routePath',
      emoji: '✅',
    );
    NavigationLogger.logStack(_navigationStack);

    return result;
  }

  /// Pops the current route off the navigator stack.
  void goBack<T>([T? result]) {
    if (context == null || !Navigator.of(context!).canPop()) {
      NavigationLogger.log(
        'Cannot Go Back',
        'No routes in stack to pop',
        emoji: '⚠️',
      );
      return;
    }

    NavigationLogger.log(
      'Going Back',
      'Result: ${result != null ? "Provided" : "None"}',
      emoji: '⬅️',
    );
    Navigator.of(context!).pop(result);

    // Update internal stack
    _removeFromStack();

    NavigationLogger.logStack(_navigationStack);
  }

  /// Pops all routes until the `predicate` returns true.
  void popUntil(String routeName) {
    if (context == null) return;

    NavigationLogger.log('Pop Until', 'Target Route: $routeName', emoji: '🔙');

    Navigator.of(context!).popUntil((route) {
      return route.settings.name == routeName;
    });

    // Clean up internal navigation stack
    final index = _navigationStack.lastIndexOf(routeName);
    if (index != -1) {
      _navigationStack.removeRange(index + 1, _navigationStack.length);
    }

    NavigationLogger.logStack(_navigationStack);
  }

  // --- Dialogs & Sheets ---

  Future<T?> openDialog<T>({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    if (context == null) return Future.value(null);
    return showDialog<T>(
      context: context!,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  Future<T?> openBottomSheet<T>({
    required WidgetBuilder builder,
    bool isScrollControlled = false,
  }) {
    if (context == null) return Future.value(null);
    return showModalBottomSheet<T>(
      context: context!,
      isScrollControlled: isScrollControlled,
      builder: builder,
    );
  }

  // --- Notification Handling ---

  Future<void> handleNotificationRoute(Map<String, dynamic> data) async {
    final route = data['route'];
    if (route != null && route is String) {
      NavigationLogger.log('Notification Nav', 'Route: $route', emoji: '🔔');
      await navigateTo(route, arguments: AppRouteArguments(data: data));
    }
  }

  // --- Deep Link Configuration ---

  /// Handles an incoming deep link URI.
  Future<void> handleDeepLink(Uri uri) async {
    if (_deepLinkConfig == null) {
      NavigationLogger.log(
        'Deep Link Warning',
        'Deep link config not set',
        emoji: '🔗',
      );
      return;
    }

    NavigationLogger.log(
      'Deep Link Received',
      'URI: ${uri.toString()}',
      emoji: '📱',
    );

    if (uri.scheme != _deepLinkConfig!.scheme ||
        uri.host != _deepLinkConfig!.host) {
      NavigationLogger.log(
        'Deep Link Error',
        'Invalid scheme or host',
        emoji: '🚫',
      );
      return;
    }

    final path = uri.path;
    final queryParams = uri.queryParameters;

    // 1. Try to find a direct match using our new regex matcher
    final match = _matchRoute(path);

    if (match != null) {
      NavigationLogger.log(
        'Deep Link Matched',
        'Path: $path -> Route: ${match.route.path}',
        emoji: '🎯',
      );
      await navigateTo(
        path, // Navigate to the actual path (e.g., /user/123)
        arguments: AppRouteArguments(
          queryParameters: uri.queryParameters,
          pathParameters: match.params,
          data: 'DeepLink',
        ),
        mode: NavigationModes.pushAndRemoveAll,
      );
      return;
    }

    // 2. Fallback to legacy path mapping if configured
    if (_deepLinkConfig!.pathMapping != null) {
      String? targetRoute;
      for (var entry in _deepLinkConfig!.pathMapping!.entries) {
        if (path.startsWith(entry.key)) {
          targetRoute = entry.value;
          break;
        }
      }

      if (targetRoute != null) {
        NavigationLogger.log(
          'Deep Link Mapped (Legacy)',
          'Path: $path -> Route: $targetRoute',
          emoji: '🎯',
        );
        await navigateTo(
          targetRoute,
          arguments: AppRouteArguments(
            queryParameters: queryParams,
            data: 'DeepLink Legacy',
          ),
          mode: NavigationModes.pushAndRemoveAll,
        );
        return;
      }
    }

    NavigationLogger.log(
      'Deep Link Error',
      'No matching route found for path: $path',
      emoji: '🚫',
    );
  }

  // --- Private Helpers ---

  Route<dynamic> _errorRoute(String path) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Navigation Error')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Error: Route not found for $path'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => navigateTo(
                  Routes.home,
                  mode: NavigationModes.pushAndRemoveAll,
                ),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Route<T> _buildPageRoute<T>({
    required Widget page,
    required String routeName,
    required AppTransition transition,
    required AppRouteArguments arguments,
    String? restorationId,
  }) {
    final settings = RouteSettings(name: routeName, arguments: arguments);
    final duration = transition.duration;

    switch (transition.type) {
      case AppTransitionType.cupertino:
        return CupertinoPageRoute(builder: (_) => page, settings: settings);

      case AppTransitionType.fade:
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        );

      case AppTransitionType.slide:
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            Offset begin;
            switch (transition.direction) {
              case AppTransitionDirection.leftToRight:
                begin = const Offset(-1.0, 0.0);
                break;
              case AppTransitionDirection.rightToLeft:
                begin = const Offset(1.0, 0.0);
                break;
              case AppTransitionDirection.topToBottom:
                begin = const Offset(0.0, -1.0);
                break;
              case AppTransitionDirection.bottomToTop:
                begin = const Offset(0.0, 1.0);
                break;
            }
            const end = Offset.zero;
            final tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: Curves.easeInOut));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );

      case AppTransitionType.scale:
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return ScaleTransition(scale: animation, child: child);
          },
        );

      case AppTransitionType.rotation:
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: duration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return RotationTransition(turns: animation, child: child);
          },
        );

      case AppTransitionType.none:
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: Duration.zero,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              child,
        );

      case AppTransitionType.material:
        return MaterialPageRoute(builder: (_) => page, settings: settings);
    }
  }
}
