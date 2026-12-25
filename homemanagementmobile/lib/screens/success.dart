import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../widgets.dart';
import 'shell.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.inspection});

  final Inspection inspection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final navigator = Navigator.of(context);
    return Scaffold(
      body: PageBody(
        children: [
          const SizedBox(height: 24),
          const Icon(Icons.check_circle, size: 88, color: Color(0xFF16A34A)),
          const SizedBox(height: 20),
          Text(
            'Your inspection is scheduled!',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Thank you for trusting us with your home. Here are your appointment details.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Card(
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.home_outlined,
                  label: 'Property',
                  value: inspection.home.fullAddress,
                ),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: MaterialLocalizations.of(context)
                      .formatFullDate(inspection.date),
                ),
                DetailRow(
                  icon: Icons.schedule,
                  label: 'Arrival window',
                  value: inspection.timeSlot,
                ),
                DetailRow(
                  icon: Icons.checklist,
                  label: 'What we\'ll inspect',
                  value: inspection.typeLabels,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () => navigator.pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (_) => const Shell(initialTab: Shell.inspectionsTab),
              ),
              (route) => route.isFirst,
            ),
            child: const Text('View my inspections'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => navigator.popUntil((route) => route.isFirst),
            child: const Text('Back to my homes'),
          ),
        ],
      ),
    );
  }
}
