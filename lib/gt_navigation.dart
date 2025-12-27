/// A production-ready Flutter navigation package with middleware, deep linking,
/// nested navigation, custom transitions, and type-safe routing.
///
/// ## Features
/// - Context-free navigation with `AppRouter()` singleton
/// - Middleware guards for route protection
/// - Deep link handling
/// - Nested navigation for tabs
/// - 7 built-in transition types
/// - Dynamic route matching with path parameters
///
/// ## Quick Start
/// ```dart
/// import 'package:gt_navigation/gt_navigation.dart';
///
/// void main() {
///   AppRouter().initialize(routes: AppPages.all);
///   runApp(MyApp());
/// }
/// ```
library;

export 'navigation_service/app_routes.dart';
export 'navigation_service/route_constants.dart';
