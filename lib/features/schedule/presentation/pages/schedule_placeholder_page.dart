import 'package:material_ui/material_ui.dart';

class SchedulePlaceholderPage extends StatelessWidget {
  const SchedulePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Schedule CRUD, recurrence, and the Kathmandu default timetable land in Phase 2.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
