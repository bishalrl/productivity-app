import 'package:material_ui/material_ui.dart';

class HistoryPlaceholderPage extends StatelessWidget {
  const HistoryPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Historical activity sessions and audit trails arrive in Phase 5.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
