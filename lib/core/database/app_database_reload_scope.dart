import 'package:flutter/widgets.dart';

class AppDatabaseReloadScope extends InheritedWidget {
  const AppDatabaseReloadScope({
    super.key,
    required this.reloadDatabase,
    required super.child,
  });

  final Future<void> Function() reloadDatabase;

  static AppDatabaseReloadScope of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppDatabaseReloadScope>();
    assert(scope != null, 'AppDatabaseReloadScope não encontrado.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppDatabaseReloadScope oldWidget) => false;
}
