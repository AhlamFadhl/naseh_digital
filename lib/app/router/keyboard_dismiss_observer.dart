import 'package:flutter/widgets.dart';

/// Dismisses the keyboard whenever the navigation stack changes.
class KeyboardDismissObserver extends NavigatorObserver {
  @override
  void didPush(Route route, Route? previousRoute) {
    _dismissKeyboard();
    super.didPush(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _dismissKeyboard();
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _dismissKeyboard();
    super.didPop(route, previousRoute);
  }

  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
}
