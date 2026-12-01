import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/app/lifecycle/activity_lifecycle_observer.dart';
import 'package:mydays/app/router.dart';
import 'package:mydays/app/theme/app_theme.dart';
import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/features/devices/presentation/providers/device_providers.dart';

class LifeOsApp extends ConsumerStatefulWidget {
  const LifeOsApp({super.key});

  @override
  ConsumerState<LifeOsApp> createState() => _LifeOsAppState();
}

class _LifeOsAppState extends ConsumerState<LifeOsApp> {
  late final ActivityLifecycleObserver _activityObserver;

  @override
  void initState() {
    super.initState();
    _activityObserver = ActivityLifecycleObserver(ref)..start();
  }

  @override
  void dispose() {
    _activityObserver.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ensure device registration side-effect is wired.
    ref.watch(deviceSessionBootstrapProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
