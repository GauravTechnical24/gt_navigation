import 'package:flutter/material.dart';
import 'package:gt_navigation/gt_navigation.dart';

void main() {
  // Initialize the router with routes and deep link configuration
  AppRouter().initialize(
    routes: AppPages.all,
    deepLinkConfig: const DeepLinkConfig(
      scheme: 'myapp',
      host: 'example.com',
    ),
    enableLogging: true,
  );
  runApp(const MyApp());
}

/// Dynamic theme switcher for the example app.
final ValueNotifier<ThemeMode> themeModeNotifier =
    ValueNotifier<ThemeMode>(ThemeMode.system);

/// Auth state notifier for interactive middleware testing.
final ValueNotifier<bool> authStateNotifier = ValueNotifier<bool>(false);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'GT Navigation Demo',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF4F46E5),
              brightness: Brightness.light,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1),
              brightness: Brightness.dark,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
              ),
            ),
          ),
          navigatorKey: AppRouter().navigatorKey,
          onGenerateRoute: AppRouter().onGenerateRoute,
          navigatorObservers: [AppRouter().routeObserver],
          initialRoute: AppRoutes.home,
        );
      },
    );
  }
}

// --- Route Constants ---

class AppRoutes {
  static const String home = '/home';
  static const String detail = '/detail/:id';
  static const String settings = '/settings';
  static const String login = '/login';
  static const String customTransition = '/custom-transition';
}

// --- Route Configurations ---

class AppPages {
  static final List<AppRoute> all = [
    AppRoute(
      path: AppRoutes.home,
      builder: (context, args) => const HomeScreen(),
      transition: const AppTransition(type: AppTransitionType.fade),
    ),
    AppRoute(
      path: AppRoutes.detail,
      builder: (context, args) => DetailScreen(args: args),
      transition: const AppTransition(
        type: AppTransitionType.slide,
        direction: AppTransitionDirection.bottomToTop,
      ),
    ),
    AppRoute(
      path: AppRoutes.settings,
      builder: (context, args) => const SettingsScreen(),
      middlewares: [AuthGuardMiddleware()],
    ),
    AppRoute(
      path: AppRoutes.login,
      builder: (context, args) => const LoginScreen(),
      transition: const AppTransition(type: AppTransitionType.material),
    ),
    AppRoute(
      path: AppRoutes.customTransition,
      builder: (context, args) => CustomTransitionScreen(args: args),
      transition: const AppTransition(
        type: AppTransitionType.scale,
        duration: Duration(milliseconds: 350),
      ),
    ),
  ];
}

// --- Middleware ---

class AuthGuardMiddleware extends AppMiddleware {
  @override
  Future<bool> canNavigate(
    BuildContext context,
    String route,
    AppRouteArguments? args,
  ) async {
    return authStateNotifier.value;
  }

  @override
  String? getRedirectRoute() => AppRoutes.login;
}

// --- Screens ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text(
          'GT Navigation Demo',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified,
                    size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 4),
                Text(
                  'v1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              themeModeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Banner
              _buildHeroBanner(theme),
              const SizedBox(height: 16),

              // Auth State Status Pill
              _buildAuthStatusCard(theme),
              const SizedBox(height: 20),

              // Dynamic Routes Section
              _buildSectionHeader(
                title: 'Dynamic Routing & Parameters',
                subtitle: 'Path pattern matching and query string extraction',
                icon: Icons.alt_route_rounded,
                color: Colors.indigo,
              ),
              const SizedBox(height: 10),
              _buildCardGroup([
                _buildActionTile(
                  icon: Icons.tag_rounded,
                  title: 'Basic Push Navigation',
                  subtitle: 'Push to /detail/123 with path parameter',
                  color: Colors.indigo,
                  onTap: () => AppRouter().navigateTo('/detail/123'),
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.travel_explore_rounded,
                  title: 'Navigation with Query Args',
                  subtitle: 'Pass query parameters: ?source=home&tab=analytics',
                  color: Colors.indigo,
                  onTap: () => AppRouter().navigateTo(
                    '/detail/456',
                    arguments: const AppRouteArguments(
                      queryParameters: {
                        'source': 'home',
                        'tab': 'analytics',
                      },
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // Middleware & Auth Guards Section
              _buildSectionHeader(
                title: 'Middleware & Route Guards',
                subtitle:
                    'Automatic authentication checks and route interception',
                icon: Icons.security_rounded,
                color: Colors.teal,
              ),
              const SizedBox(height: 10),
              _buildCardGroup([
                _buildActionTile(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Protected Route (Auth Guard)',
                  subtitle:
                      'Access /settings (Redirects to /login if logged out)',
                  color: Colors.teal,
                  onTap: () => AppRouter().navigateTo(AppRoutes.settings),
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.login_rounded,
                  title: 'Direct Login Screen',
                  subtitle: 'Navigate directly to authentication screen',
                  color: Colors.teal,
                  onTap: () => AppRouter().navigateTo(AppRoutes.login),
                ),
              ]),
              const SizedBox(height: 24),

              // Context-Free Dialogs & Overlays Section
              _buildSectionHeader(
                title: 'Context-Free Overlays',
                subtitle:
                    'Open global dialogs and bottom sheets without BuildContext',
                icon: Icons.layers_rounded,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 10),
              _buildCardGroup([
                _buildActionTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Show Dialog (Context-Free)',
                  subtitle: 'Trigger AlertDialog globally via AppRouter()',
                  color: Colors.deepPurple,
                  onTap: _showGlobalDialog,
                ),
                const Divider(height: 1),
                _buildActionTile(
                  icon: Icons.animation_rounded,
                  title: 'Custom Scale Transition',
                  subtitle: 'Navigate with scale & fade animation',
                  color: Colors.deepPurple,
                  onTap: () => AppRouter().navigateTo(
                    AppRoutes.customTransition,
                    arguments: const AppRouteArguments(
                      queryParameters: {'transition': 'Scale'},
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 24),

              // Deep Linking Section
              _buildSectionHeader(
                title: 'Deep Link Engine',
                subtitle: 'Seamless URL parsing for custom schemes and domains',
                icon: Icons.link_rounded,
                color: Colors.amber.shade800,
              ),
              const SizedBox(height: 10),
              _buildCardGroup([
                _buildActionTile(
                  icon: Icons.open_in_browser_rounded,
                  title: 'Simulate Deep Link',
                  subtitle:
                      'Parse: myapp://example.com/detail/999?ref=deeplink',
                  color: Colors.amber.shade800,
                  onTap: () => AppRouter().handleDeepLink(
                    Uri.parse('myapp://example.com/detail/999?ref=deeplink'),
                  ),
                ),
              ]),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.14),
            theme.colorScheme.secondary.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.navigation_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GT Navigation Studio',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      'Guards • Deep Links • Custom Transitions',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildBadge(theme, 'Context-Free'),
              _buildBadge(theme, 'Type-Safe Args'),
              _buildBadge(theme, 'Middleware Guards'),
              _buildBadge(theme, 'Deep Linking'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAuthStatusCard(ThemeData theme) {
    return ValueListenableBuilder<bool>(
      valueListenable: authStateNotifier,
      builder: (context, isLoggedIn, _) {
        final color =
            isLoggedIn ? const Color(0xFF10B981) : Colors.amber.shade800;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                isLoggedIn
                    ? Icons.check_circle_rounded
                    : Icons.lock_clock_rounded,
                color: color,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLoggedIn ? 'Authenticated State' : 'Guest / Logged Out',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: color,
                      ),
                    ),
                    Text(
                      isLoggedIn
                          ? 'Protected routes (/settings) will open directly'
                          : 'Protected routes will trigger AuthGuard -> /login',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  authStateNotifier.value = !isLoggedIn;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      content: Text(
                        authStateNotifier.value
                            ? 'Switched to Authenticated'
                            : 'Switched to Logged Out',
                      ),
                    ),
                  );
                },
                child: Text(isLoggedIn ? 'Logout' : 'Authenticate'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadge(ThemeData theme, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCardGroup(List<Widget> children) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      child: Column(children: children),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  void _showGlobalDialog() {
    AppRouter().openDialog(
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: Color(0xFF4F46E5)),
            SizedBox(width: 10),
            Text('Context-Free Dialog'),
          ],
        ),
        content: const Text(
          'This dialog was triggered via AppRouter().openDialog() without requiring direct BuildContext in the caller function!',
        ),
        actions: [
          FilledButton(
            onPressed: () => AppRouter().goBack(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final AppRouteArguments? args;

  const DetailScreen({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = args?.getString('id') ?? 'Unknown';
    final source = args?.getString('source') ?? 'Direct';
    final ref = args?.getString('ref') ?? 'None';
    final tab = args?.getString('tab') ?? 'Default';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Screen'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'ID: $id',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildInfoRow('Source', source),
                      const Divider(),
                      _buildInfoRow('Referrer', ref),
                      const Divider(),
                      _buildInfoRow('Active Tab', tab),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => AppRouter().goBack(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Go Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings (Protected)'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  size: 64,
                  color: Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Protected Route Cleared!',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'AuthGuardMiddleware verified your authenticated session.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 28),
              FilledButton.tonalIcon(
                onPressed: () {
                  authStateNotifier.value = false;
                  AppRouter().navigateTo(
                    AppRoutes.login,
                    mode: NavigationModes.pushAndRemoveAll,
                  );
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out & Reset'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_rounded,
                  size: 64,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Authentication Required',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please sign in to access protected routes.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () {
                  authStateNotifier.value = true;
                  AppRouter().navigateTo(
                    AppRoutes.home,
                    mode: NavigationModes.pushReplacement,
                  );
                },
                icon: const Icon(Icons.login_rounded),
                label: const Text('Sign In & Return Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CustomTransitionScreen extends StatelessWidget {
  final AppRouteArguments? args;

  const CustomTransitionScreen({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transitionName = args?.getString('transition') ?? 'Scale';

    return Scaffold(
      appBar: AppBar(
        title: Text('$transitionName Transition'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 64,
                color: Color(0xFF4F46E5),
              ),
              const SizedBox(height: 20),
              Text(
                'Animated Screen Transition',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Rendered with AppTransitionType.${transitionName.toLowerCase()}',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: () => AppRouter().goBack(),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back to Studio'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
