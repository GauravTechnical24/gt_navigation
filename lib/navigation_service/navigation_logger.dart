import 'dart:developer' as developer;

/// A dedicated logger for navigation events.
class NavigationLogger {
  static bool _enableLogging = true;

  static void enable(bool enable) {
    _enableLogging = enable;
  }

  static void log(String title, String message, {String emoji = '🧭'}) {
    if (!_enableLogging) return;

    developer.log(
      '┌─── $emoji $title ───',
      name: 'AppRouter',
      time: DateTime.now(),
    );
    developer.log('│ $message', name: 'AppRouter');
    developer.log('└───────────────────────────', name: 'AppRouter');
  }

  static void logStack(List<String> stack) {
    if (!_enableLogging || stack.isEmpty) return;

    developer.log(
      '┌─── 📚 Navigation Stack (Size: ${stack.length}) ───',
      name: 'AppRouter',
    );
    for (int i = 0; i < stack.length; i++) {
      final prefix = i == stack.length - 1 ? '│ ➤' : '│  ';
      developer.log('$prefix ${i + 1}. ${stack[i]}', name: 'AppRouter');
    }
    developer.log(
      '└──────────────────────────────────────────',
      name: 'AppRouter',
    );
  }
}
