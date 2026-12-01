import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/core/providers/core_providers.dart';
import 'package:mydays/features/auth/presentation/providers/auth_providers.dart';

/// Touches Firestore lastActive on resume, throttled inside the repository.
class ActivityLifecycleObserver with WidgetsBindingObserver {
  ActivityLifecycleObserver(this._ref);

  final WidgetRef _ref;

  void start() {
    WidgetsBinding.instance.addObserver(this);
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _touch();
    }
  }

  Future<void> _touch() async {
    final user = _ref.read(authStateProvider).asData?.value;
    if (user == null) return;
    await _ref.read(deviceRepositoryProvider).touchLastActive(userId: user.id);
  }
}
