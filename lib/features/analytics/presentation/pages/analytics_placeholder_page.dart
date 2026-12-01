import 'package:material_ui/material_ui.dart';

class AnalyticsPlaceholderPage extends StatelessWidget {
  const AnalyticsPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Productivity charts and trend reports arrive in Phase 6.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
