import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../repository.dart';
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
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    // Late in the day there is nothing left to book until tomorrow
    final first = openTimeSlots(today, now).isEmpty
        ? DateUtils.addDaysToDate(today, 1)
        : today;
    final chosen = _date;
    final picked = await showDatePicker(
      context: context,
      initialDate: chosen == null || chosen.isBefore(first) ? first : chosen,
      firstDate: first,
      lastDate: DateUtils.addMonthsToMonthDate(today, 12),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      if (!openTimeSlots(picked, DateTime.now()).contains(_timeSlot)) {
        _timeSlot = null;
      }
    });
  }

  Future<void> _submit(DateTime date, String timeSlot) async {
    // The window may have started while this screen was open
    if (!openTimeSlots(date, DateTime.now()).contains(timeSlot)) {
      setState(() => _timeSlot = null);
      showError(
        context,
        const UserMessage(
          'That arrival window has already started. Please choose another.',
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    final inspection = Inspection(
      assessorId: widget.home.assessorId,
      address: widget.home.fullAddress,
      types: {..._types},
      date: date,
      timeSlot: timeSlot,
      notes: _notes.text.trim(),
    );
    try {
      await AppScope.of(context).schedule(inspection);
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showError(context, error);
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
    final openSlots = date == null
        ? timeSlots
        : openTimeSlots(date, DateTime.now());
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
                  onSelected: openSlots.contains(slot)
                      ? (_) => setState(() => _timeSlot = slot)
                      : null,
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
