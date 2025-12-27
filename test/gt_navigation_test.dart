import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gt_navigation/gt_navigation.dart';

void main() {
  group('AppRoute', () {
    test('matches simple static path', () {
      final route = AppRoute(
        path: '/home',
        builder: (context, args) => const Placeholder(),
      );

      expect(route.matches('/home'), isTrue);
      expect(route.matches('/home/'), isTrue);
      expect(route.matches('/other'), isFalse);
    });

    test('matches dynamic path with single parameter', () {
      final route = AppRoute(
        path: '/user/:id',
        builder: (context, args) => const Placeholder(),
      );

      expect(route.matches('/user/123'), isTrue);
      expect(route.matches('/user/alice'), isTrue);
      expect(route.matches('/user/'), isFalse);
      expect(route.matches('/other/123'), isFalse);
    });

    test('matches dynamic path with multiple parameters', () {
      final route = AppRoute(
        path: '/user/:userId/posts/:postId',
        builder: (context, args) => const Placeholder(),
      );

      expect(route.matches('/user/42/posts/99'), isTrue);
      expect(route.matches('/user/alice/posts/hello'), isTrue);
      expect(route.matches('/user/42'), isFalse);
    });

    test('extracts single path parameter', () {
      final route = AppRoute(
        path: '/user/:id',
        builder: (context, args) => const Placeholder(),
      );

      final params = route.extractParameters('/user/123');
      expect(params['id'], '123');
    });

    test('extracts multiple path parameters', () {
      final route = AppRoute(
        path: '/user/:userId/posts/:postId',
        builder: (context, args) => const Placeholder(),
      );

      final params = route.extractParameters('/user/alice/posts/99');
      expect(params['userId'], 'alice');
      expect(params['postId'], '99');
    });
  });

  group('AppRouteArguments', () {
    test('getString returns value from path parameters', () {
      const args = AppRouteArguments(
        pathParameters: {'id': '123'},
      );

      expect(args.getString('id'), '123');
    });

    test('getString returns value from query parameters', () {
      const args = AppRouteArguments(
        queryParameters: {'source': 'email'},
      );

      expect(args.getString('source'), 'email');
    });

    test('getInt parses integer from parameters', () {
      const args = AppRouteArguments(
        pathParameters: {'id': '42'},
      );

      expect(args.getInt('id'), 42);
    });

    test('getDouble parses double from parameters', () {
      const args = AppRouteArguments(
        queryParameters: {'price': '19.99'},
      );

      expect(args.getDouble('price'), 19.99);
    });

    test('getBool parses boolean from parameters', () {
      const args = AppRouteArguments(
        queryParameters: {'active': 'true', 'disabled': 'false'},
      );

      expect(args.getBool('active'), isTrue);
      expect(args.getBool('disabled'), isFalse);
    });

    test('getString returns null for missing key', () {
      const args = AppRouteArguments();

      expect(args.getString('missing'), isNull);
    });

    test('toMap merges all argument sources', () {
      const args = AppRouteArguments(
        data: {'key': 'value'},
        pathParameters: {'id': '123'},
        queryParameters: {'source': 'test'},
      );

      final map = args.toMap();
      expect(map['data'], {'key': 'value'});
      expect(map['id'], '123');
      expect(map['source'], 'test');
    });
  });

  group('AppRouter', () {
    test('singleton returns same instance', () {
      final router1 = AppRouter();
      final router2 = AppRouter();

      expect(identical(router1, router2), isTrue);
    });

    test('initialize registers routes', () {
      final router = AppRouter();
      router.initialize(
        routes: [
          AppRoute(
            path: '/home',
            builder: (context, args) => const Placeholder(),
          ),
        ],
      );

      // Router should have a navigator key
      expect(router.navigatorKey, isNotNull);
    });

    test('navigationStack starts empty', () {
      final router = AppRouter();
      router.initialize(routes: []);

      expect(router.navigationStack, isEmpty);
    });
  });

  group('AppTransition', () {
    test('default values are set correctly', () {
      const transition = AppTransition();

      expect(transition.type, AppTransitionType.material);
      expect(transition.direction, AppTransitionDirection.rightToLeft);
      expect(transition.duration, const Duration(milliseconds: 300));
    });

    test('custom values are respected', () {
      const transition = AppTransition(
        type: AppTransitionType.fade,
        direction: AppTransitionDirection.bottomToTop,
        duration: Duration(milliseconds: 500),
      );

      expect(transition.type, AppTransitionType.fade);
      expect(transition.direction, AppTransitionDirection.bottomToTop);
      expect(transition.duration, const Duration(milliseconds: 500));
    });
  });

  group('Routes', () {
    test('route constants are defined', () {
      expect(Routes.home, '/home');
      expect(Routes.login, '/login');
      expect(Routes.settings, '/settings');
    });
  });
}
