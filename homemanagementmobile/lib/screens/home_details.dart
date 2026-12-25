import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'schedule.dart';

void openHome(BuildContext context, Home home) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => HomeDetailsScreen(home: home)));

class HomeDetailsScreen extends StatefulWidget {
  const HomeDetailsScreen({super.key, required this.home});

  final Home home;

  @override
  State<HomeDetailsScreen> createState() => _HomeDetailsScreenState();
}

class _HomeDetailsScreenState extends State<HomeDetailsScreen> {
  bool _adding = false;

  Future<void> _add() async {
    setState(() => _adding = true);
    try {
      await AppScope.of(context).addHome(widget.home);
    } catch (error) {
      if (mounted) showError(context, error);
    }
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) {
    final home = widget.home;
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

    final owner = [
      if (home.ownerNames.isNotEmpty)
        (
          Icons.person_outline,
          home.ownerNames.length == 1 ? 'Name' : 'Names',
          home.ownerNames.join('\n'),
        ),
      if (home.ownerMailingAddress case final address?)
        (Icons.mail_outline, 'Mailing address', address),
      if (home.ownerOccupied case final occupied?)
        (Icons.key_outlined, 'Owner lives here', occupied ? 'Yes' : 'No'),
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
          if (owner.isNotEmpty) _Section(title: 'Owner', rows: owner),
          if (facts.isNotEmpty) _Section(title: 'Home', rows: facts),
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
              onPressed: _adding ? null : _add,
              icon: const Icon(Icons.add_home_outlined),
              label: Text(_adding ? 'Adding...' : 'Add to my homes'),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<(IconData, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Card(
          child: Column(
            children: [
              for (final (icon, label, value) in rows)
                DetailRow(icon: icon, label: label, value: value),
            ],
          ),
        ),
      ],
    );
  }
}
