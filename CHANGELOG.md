# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-12-27

### Added

#### Core Navigation
- `AppRouter` singleton for context-free navigation throughout the app
- `AppRoute` class with regex-based path matching for dynamic routes (e.g., `/user/:id`)
- `AppRouteArguments` with type-safe getters (`getString`, `getInt`, `getDouble`, `getBool`)
- Multiple navigation modes: `push`, `pushReplacement`, `pushAndRemoveUntil`, `pushAndRemoveAll`

#### Route Management
- `Routes` class for centralized, type-safe route definitions
- Path parameter extraction from dynamic routes
- Query parameter support

#### Middleware System
- `AppMiddleware` abstract class for navigation guards
- `AuthMiddleware` example implementation for authentication checks
- Automatic redirect on blocked navigation

#### Transitions
- 7 built-in transition types: `material`, `cupertino`, `fade`, `slide`, `scale`, `rotation`, `none`
- Configurable transition direction: `leftToRight`, `rightToLeft`, `topToBottom`, `bottomToTop`
- Custom transition duration

#### Deep Linking
- `DeepLinkConfig` for scheme and host configuration
- Automatic deep link parsing and routing
- `handleDeepLink` and `handleNotificationRoute` methods

#### UI Helpers
- `openDialog` for context-free dialog display
- `openBottomSheet` for context-free bottom sheet display
- `NestedNavigator` widget for tabs and multi-pane layouts

#### Observability
- `AppRouterObserver` for route lifecycle tracking
- `NavigationLogger` for debug logging
- Built-in navigation stack tracking

#### Memory Management
- Stack size limiting to prevent unbounded growth
- Proper dispose method for cleanup
