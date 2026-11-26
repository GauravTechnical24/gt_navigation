import 'package:flutter_test/flutter_test.dart';
import 'package:example/main.dart';
import 'package:gt_navigation/gt_navigation.dart';

void main() {
  testWidgets('GT Navigation Demo HomeScreen renders correctly', (
    WidgetTester tester,
  ) async {
    // Re-initialize AppRouter for test environment
    AppRouter().initialize(
      routes: AppPages.all,
      deepLinkConfig: const DeepLinkConfig(
        scheme: 'myapp',
        host: 'example.com',
      ),
      enableLogging: false,
    );

    // Build the widget tree
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify AppBar title is present
    expect(find.text('GT Navigation Demo'), findsOneWidget);

    // Verify navigation action titles are present in the layout
    expect(find.text('Basic Push Navigation'), findsOneWidget);
    expect(find.text('Navigation with Query Args'), findsOneWidget);
    expect(find.text('Protected Route (Auth Guard)'), findsOneWidget);
    expect(find.text('Simulate Deep Link'), findsOneWidget);

    // Scroll until dialog trigger tile is visible in the viewport
    final dialogFinder = find.text('Show Dialog (Context-Free)');
    await tester.scrollUntilVisible(dialogFinder, 200);
    await tester.pumpAndSettle();

    // Tap on context-free dialog tile
    await tester.tap(dialogFinder);
    await tester.pumpAndSettle();

    // Verify dialog content renders
    expect(find.text('Context-Free Dialog'), findsOneWidget);
    expect(find.text('Got it'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    // Verify dialog closed
    expect(find.text('Context-Free Dialog'), findsNothing);
  });
}
