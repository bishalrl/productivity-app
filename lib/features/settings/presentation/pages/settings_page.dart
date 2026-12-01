import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mydays/core/constants/app_constants.dart';
import 'package:mydays/features/auth/presentation/providers/auth_providers.dart';
import 'package:mydays/features/devices/presentation/providers/device_providers.dart';
import 'package:mydays/core/providers/core_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final devices = ref.watch(registeredDevicesProvider);
    final busy = ref.watch(authControllerProvider).isLoading;
    final firebaseReady = ref.watch(firebaseAvailableProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          auth.when(
            data: (user) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Account'),
              subtitle: Text(user?.email ?? 'Signed out'),
            ),
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Auth error: $e'),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Timezone'),
            subtitle: Text(AppConstants.defaultTimezone),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Firebase'),
            subtitle: Text(
              firebaseReady ? 'Connected' : 'Not configured — app runs in local UI mode',
            ),
          ),
          const SizedBox(height: 8),
          Text('Registered devices', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          devices.when(
            data: (list) {
              if (list.isEmpty) {
                return const Text('No devices registered yet.');
              }
              return Column(
                children: list
                    .map(
                      (d) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(_platformIcon(d.platform)),
                        title: Text(d.name),
                        subtitle: Text(
                          '${d.platform} · last active ${_relative(d.lastActiveAt)}',
                        ),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('Could not load devices: $e'),
          ),
          const SizedBox(height: 24),
          FilledButton.tonal(
            onPressed: busy
                ? null
                : () async {
                    final error =
                        await ref.read(authControllerProvider.notifier).signOut();
                    if (context.mounted && error != null) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(error)));
                    }
                  },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  IconData _platformIcon(String platform) {
    switch (platform) {
      case 'android':
        return Icons.phone_android;
      case 'ios':
        return Icons.phone_iphone;
      case 'macos':
        return Icons.laptop_mac;
      case 'windows':
        return Icons.desktop_windows;
      default:
        return Icons.devices;
    }
  }

  String _relative(DateTime time) {
    final diff = DateTime.now().toUtc().difference(time.toUtc());
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
