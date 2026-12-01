import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/features/auth/presentation/providers/auth_providers.dart';
import 'package:mydays/features/devices/presentation/providers/device_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final device = ref.watch(currentDeviceProvider);
    final theme = Theme.of(context);
    final timeFormat = DateFormat.jm();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Dashboard', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Current and next activity will appear here in Phase 2.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          auth.when(
            data: (user) => _InfoCard(
              title: 'Signed in',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user?.email ?? 'Unknown user'),
                  const SizedBox(height: 4),
                  Text(
                    'Timezone: ${AppConstants.defaultTimezone}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            loading: () => const _InfoCard(
              title: 'Signed in',
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => _InfoCard(
              title: 'Signed in',
              child: Text('Auth error: $e'),
            ),
          ),
          const SizedBox(height: 12),
          device.when(
            data: (value) {
              if (value == null) {
                return const _InfoCard(
                  title: 'This device',
                  child: Text('Device not registered yet.'),
                );
              }
              return _InfoCard(
                title: 'This device',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value.name),
                    const SizedBox(height: 4),
                    Text(
                      '${value.platform} · ${value.activityStatus}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last active: ${timeFormat.format(value.lastActiveAt.toLocal())}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            },
            loading: () => const _InfoCard(
              title: 'This device',
              child: LinearProgressIndicator(),
            ),
            error: (e, _) => _InfoCard(
              title: 'This device',
              child: Text('Device error: $e'),
            ),
          ),
          const SizedBox(height: 12),
          const _InfoCard(
            title: 'Today',
            child: Text(
              'Schedule sync, current activity, and hydration progress arrive in later phases.',
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.35),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}
