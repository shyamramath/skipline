import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets.dart';
import 'success.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.home});

  final Home home;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _notes = TextEditingController();
  final _types = {...InspectionType.values};
  DateTime? _date;
  String? _timeSlot;
  bool _submitting = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: today,
      lastDate: DateUtils.addMonthsToMonthDate(today, 12),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _submit(DateTime date, String timeSlot) async {
    setState(() => _submitting = true);
    final inspection = Inspection(
      home: widget.home,
      types: {..._types},
      date: date,
      timeSlot: timeSlot,
      notes: _notes.text.trim(),
    );
    try {
      await AppScope.of(context).schedule(inspection);
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Something went wrong. Please try again.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    // Clears the form from the back stack, so Back can't book it twice
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SuccessScreen(inspection: inspection),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;
    final timeSlot = _timeSlot;
    final ready =
        date != null && timeSlot != null && _types.isNotEmpty && !_submitting;

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule an inspection')),
      body: PageBody(
        children: [
          Card(
            child: DetailRow(
              icon: Icons.home_outlined,
              label: 'Property',
              value: widget.home.fullAddress,
            ),
          ),
          const _Heading('What should we inspect?'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final type in InspectionType.values)
                FilterChip(
                  label: Text(type.label),
                  selected: _types.contains(type),
                  onSelected: (selected) => setState(
                    () => selected ? _types.add(type) : _types.remove(type),
                  ),
                ),
            ],
          ),
          const _Heading('Choose a date'),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              date == null
                  ? 'Select a date'
                  : MaterialLocalizations.of(context).formatFullDate(date),
            ),
          ),
          const _Heading('Choose an arrival window'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final slot in timeSlots)
                ChoiceChip(
                  label: Text(slot),
                  selected: slot == timeSlot,
                  onSelected: (_) => setState(() => _timeSlot = slot),
                ),
            ],
          ),
          const _Heading('Notes (optional)'),
          TextField(
            controller: _notes,
            maxLines: 3,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Any special instructions or areas of concern',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: ready ? () => _submit(date, timeSlot) : null,
            child: Text(_submitting ? 'Scheduling...' : 'Schedule inspection'),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}
