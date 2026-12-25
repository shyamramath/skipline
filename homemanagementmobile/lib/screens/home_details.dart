import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'schedule.dart';

void openHome(BuildContext context, Home home) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => HomeDetailsScreen(home: home)));

class HomeDetailsScreen extends StatelessWidget {
  const HomeDetailsScreen({super.key, required this.home});

  final Home home;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final bathrooms = home.bathrooms;
    // Some homes come back without every detail, so blanks are left out
    final facts = [
      if (home.propertyType case final type?)
        (Icons.home_work_outlined, 'Type', type),
      if (home.bedrooms case final count?)
        (Icons.bed_outlined, 'Bedrooms', '$count'),
      if (bathrooms != null)
        (
          Icons.bathtub_outlined,
          'Bathrooms',
          bathrooms % 1 == 0 ? '${bathrooms.toInt()}' : '$bathrooms',
        ),
      if (home.squareFootage case final size?)
        (
          Icons.square_foot,
          'Size',
          '${MaterialLocalizations.of(context).formatDecimal(size)} sq ft',
        ),
      if (home.yearBuilt case final year?)
        (Icons.calendar_today_outlined, 'Year built', '$year'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Home details')),
      body: PageBody(
        children: [
          Text(
            home.addressLine1,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(home.cityLine, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                for (final (icon, label, value) in facts)
                  DetailRow(icon: icon, label: label, value: value),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (state.owns(home))
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ScheduleScreen(home: home),
                ),
              ),
              icon: const Icon(Icons.event_available),
              label: const Text('Schedule an inspection'),
            )
          else
            FilledButton.icon(
              onPressed: () => state.addHome(home),
              icon: const Icon(Icons.add_home_outlined),
              label: const Text('Add to my homes'),
            ),
        ],
      ),
    );
  }
}
