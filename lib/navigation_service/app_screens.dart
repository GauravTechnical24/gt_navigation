import 'package:flutter/material.dart';
import 'app_routes.dart';

// --- Screens ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Navigation Showcase 🧭')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Basic Navigation'),
          _buildNavButton(
            context,
            'Push Detail (Path Args)',
            () => AppRouter().navigateTo('/detail/123'),
            subtitle: 'Route: /detail/123',
          ),
          _buildNavButton(
            context,
            'Push Detail (Query Args)',
            () => AppRouter().navigateTo(
              '/detail/999',
              arguments: const AppRouteArguments(
                queryParameters: {'source': 'dashboard'},
              ),
            ),
            subtitle: 'Route: /detail/999?source=dashboard',
          ),

          _buildSectionHeader('UI Patterns'),
          _buildNavButton(
            context,
            'Nested Navigation (Tabs)',
            () => AppRouter().navigateTo(Routes.tabs),
            subtitle: 'Independent navigation stack',
          ),
          _buildNavButton(
            context,
            'Dialogs & Sheets',
            () => _showDialogDemo(),
            subtitle: 'Global key based dialogs',
          ),

          _buildSectionHeader('Transitions'),
          _buildNavButton(
            context,
            'Transition Demos',
            () => AppRouter().navigateTo(Routes.transitions),
            subtitle: 'Slide, Fade, Scale, Rotation',
          ),

          _buildSectionHeader('Advanced'),
          _buildNavButton(
            context,
            'Protected Route (Auth Guard)',
            () => AppRouter().navigateTo(Routes.settings),
            subtitle: 'Redirects to Login if not auth',
          ),
          _buildNavButton(
            context,
            'Deep Link Simulation',
            () => AppRouter().handleDeepLink(
              Uri.parse('myapp://example.com/detail/777?ref=simulated'),
            ),
            subtitle: 'myapp://example.com/detail/777',
          ),
          _buildNavButton(
            context,
            'Logout (Clear Stack)',
            () => AppRouter().navigateTo(
              Routes.login,
              mode: NavigationModes.pushAndRemoveAll,
            ),
            color: Colors.red.shade100,
            textColor: Colors.red.shade900,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.indigo,
        ),
      ),
    );
  }

  Widget _buildNavButton(
    BuildContext context,
    String title,
    VoidCallback onPressed, {
    String? subtitle,
    Color? color,
    Color? textColor,
  }) {
    return Card(
      elevation: 0,
      color: color ?? Colors.grey.shade100,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
        ),
        subtitle: subtitle != null
            ? Text(subtitle, style: const TextStyle(fontSize: 12))
            : null,
        trailing: const Icon(Icons.chevron_right),
        onTap: onPressed,
      ),
    );
  }

  void _showDialogDemo() {
    AppRouter().openDialog(
      builder: (_) => AlertDialog(
        title: const Text('Global Dialog'),
        content: const Text(
          'This dialog was opened without a direct BuildContext using AppRouter!',
        ),
        actions: [
          TextButton(
            onPressed: () => AppRouter().goBack(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// --- Middleware Implementation ---

class AuthGuardMiddleware extends AppMiddleware {
  @override
  Future<bool> canNavigate(
    BuildContext context,
    String route,
    AppRouteArguments? args,
  ) async {
    return MockAuthService.isLoggedIn;
  }

  @override
  String? getRedirectRoute() => Routes.login;
}

class DetailScreen extends StatelessWidget {
  final AppRouteArguments? args;
  const DetailScreen({super.key, this.args});

  @override
  Widget build(BuildContext context) {
    final id = args?.getString('id') ?? 'N/A';
    final source = args?.getString('source') ?? 'None';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Screen')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, size: 64, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              'ID: $id',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              'Source: $source',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => AppRouter().goBack(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _currentIndex = 0;
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedNavigator(
        navigatorKey: _navigatorKey,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          Widget page;
          if (settings.name == '/') {
            page = _buildTabContent('Tab 1 Home');
          } else if (settings.name == '/sub') {
            page = _buildTabContent('Tab 1 Sub-Page', isSub: true);
          } else {
            page = const Center(child: Text('Unknown'));
          }
          return MaterialPageRoute(builder: (_) => page);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildTabContent(String text, {bool isSub = false}) {
    return Scaffold(
      appBar: AppBar(
        title: Text(text),
        backgroundColor: Colors.teal,
        leading: isSub
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => _navigatorKey.currentState?.pop(),
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => AppRouter().goBack(),
              ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 20),
            if (!isSub)
              ElevatedButton(
                onPressed: () => _navigatorKey.currentState?.pushNamed('/sub'),
                child: const Text('Go to Sub-Page (Nested)'),
              ),
          ],
        ),
      ),
    );
  }
}

class TransitionDemoScreen extends StatelessWidget {
  const TransitionDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transitions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildItem('Fade', AppTransitionType.fade),
          _buildItem(
            'Slide (Bottom to Top)',
            AppTransitionType.slide,
            dir: AppTransitionDirection.bottomToTop,
          ),
          _buildItem('Scale', AppTransitionType.scale),
          _buildItem('Rotation', AppTransitionType.rotation),
          _buildItem('Cupertino', AppTransitionType.cupertino),
        ],
      ),
    );
  }

  Widget _buildItem(
    String title,
    AppTransitionType type, {
    AppTransitionDirection? dir,
  }) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.play_arrow),
        onTap: () {
          AppRouter().navigateTo(
            Routes.detail,
            arguments: const AppRouteArguments(
              pathParameters: {'id': 'TRANSITION_TEST'},
            ),
            transition: AppTransition(
              type: type,
              direction: dir ?? AppTransitionDirection.rightToLeft,
            ),
          );
        },
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 64, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              'Secure Area: Authenticated!',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => MockAuthService.logout(),
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Please Login to Continue'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await MockAuthService.login();
                AppRouter().navigateTo(
                  Routes.home,
                  mode: NavigationModes.pushReplacement,
                );
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

// Mock Auth Service
class MockAuthService {
  static bool isLoggedIn = false;

  static Future<void> login() async {
    await Future.delayed(const Duration(milliseconds: 500));
    isLoggedIn = true;
  }

  static void logout() {
    isLoggedIn = false;
    AppRouter().navigateTo(
      Routes.login,
      mode: NavigationModes.pushAndRemoveAll,
    );
  }
}
