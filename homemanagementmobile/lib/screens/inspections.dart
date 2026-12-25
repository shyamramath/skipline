import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';

class InspectionsView extends StatelessWidget {
  const InspectionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final inspections = AppScope.of(context).inspections;
    return PageBody(
      children: [
        if (inspections.isEmpty)
          const EmptyMessage(
            icon: Icons.event_note_outlined,
            text: 'No inspections yet. Open one of your homes to schedule a visit.',
          ),
        for (final inspection in inspections) ...[
          _InspectionCard(inspection),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _InspectionCard extends StatelessWidget {
  const _InspectionCard(this.inspection);

  final Inspection inspection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (inspection.status) {
      InspectionStatus.scheduled => theme.colorScheme.primary,
      InspectionStatus.inProgress => const Color(0xFFD97706),
      InspectionStatus.completed => const Color(0xFF16A34A),
    };
    final date = MaterialLocalizations.of(context)
        .formatFullDate(inspection.date);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              inspection.status.label,
              style: theme.textTheme.labelLarge?.copyWith(color: color),
            ),
            const SizedBox(height: 6),
            Text(
              inspection.home.fullAddress,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text('$date\n${inspection.timeSlot}'),
            const SizedBox(height: 6),
            Text(inspection.typeLabels, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
