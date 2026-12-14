import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/application.dart';
import '../services/calendar_link.dart';
import '../widgets/format.dart';
import '../widgets/trail_timeline.dart';

/// What the form sends back. A null application means "delete".
class FormResult {
  const FormResult.save(Application this.application);
  const FormResult.delete() : application = null;

  final Application? application;
}

/// Adds a new application, or edits one if [existing] is given.
class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({super.key, this.existing});

  final Application? existing;

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _notes;
  late final TextEditingController _link;
  DateTime? _interview;
  DateTime? _followedUpOn;
  late DateTime _date;
  late ApplicationStatus _status;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _company = TextEditingController(text: existing?.company ?? '');
    _role = TextEditingController(text: existing?.role ?? '');
    _notes = TextEditingController(text: existing?.notes ?? '');
    _date = existing?.dateApplied ?? DateUtils.dateOnly(DateTime.now());
    _status = existing?.status ?? ApplicationStatus.applied;
    _link = TextEditingController(text: existing?.jobLink ?? '');
    _interview = existing?.interviewDate;
    _followedUpOn = existing?.followedUpOn;
  }

  @override
  void dispose() {
    _company.dispose();
    _role.dispose();
    _notes.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickInterview() async {
    final current = _interview ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _interview == null
          ? const TimeOfDay(hour: 9, minute: 0)
          : TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;
    setState(() {
      _interview = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _open(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final application = Application(
      id: widget.existing?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      company: _company.text.trim(),
      role: _role.text.trim(),
      dateApplied: _date,
      status: _status,
      notes: _notes.text.trim(),
      jobLink: _link.text.trim(),
      interviewDate: _interview,
      followedUpOn: _followedUpOn,
      history: Application.updateHistory(
        previous: widget.existing,
        status: _status,
        dateApplied: _date,
        today: DateUtils.dateOnly(DateTime.now()),
      ),
    );
    Navigator.pop(context, FormResult.save(application));
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete application?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.pop(context, const FormResult.delete());
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit application' : 'New application'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                TextFormField(
                  controller: _company,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Company',
                    prefixIcon: Icon(Icons.business),
                  ),
                  validator: _required,
                ),
                TextFormField(
                  controller: _role,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Role',
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  validator: _required,
                ),
                DropdownButtonFormField<ApplicationStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                  items: [
                    for (final status in ApplicationStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: (value) => _status = value ?? _status,
                ),
                OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Applied on ${_date.day}/${_date.month}/${_date.year}',
                  ),
                ),
                TextFormField(
                  controller: _link,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: 'Job link (optional)',
                    prefixIcon: const Icon(Icons.link),
                    suffixIcon: IconButton(
                      tooltip: 'Open link',
                      icon: const Icon(Icons.open_in_new),
                      onPressed: () {
                        final uri = parseJobLink(_link.text);
                        if (uri != null) _open(uri);
                      },
                    ),
                  ),
                  validator: (value) =>
                      value == null ||
                              value.trim().isEmpty ||
                              parseJobLink(value) != null
                          ? null
                          : 'Enter a valid web link',
                ),
                OutlinedButton.icon(
                  onPressed: _pickInterview,
                  icon: const Icon(Icons.event),
                  label: Text(
                    _interview == null
                        ? 'Set interview date (optional)'
                        : 'Interview: ${formatDateTime(_interview!)}',
                  ),
                ),
                if (_interview != null)
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () => _open(interviewCalendarLink(
                          _company.text.trim(),
                          _role.text.trim(),
                          _interview!,
                        )),
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: const Text('Add reminder to calendar'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _interview = null),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                if (widget.existing?.needsFollowUp(DateTime.now()) ?? false)
                  FilledButton.tonalIcon(
                    onPressed: _followedUpOn != null &&
                            DateUtils.isSameDay(_followedUpOn, DateTime.now())
                        ? null
                        : () => setState(() => _followedUpOn = DateTime.now()),
                    icon: const Icon(Icons.mark_email_read_outlined),
                    label: const Text('I followed up today'),
                  ),
                TextFormField(
                  controller: _notes,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 6,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                FilledButton(onPressed: _save, child: const Text('Save')),
                if (_isEditing) ...[
                  Text('Your trail',
                      style: Theme.of(context).textTheme.titleMedium),
                  TrailTimeline(widget.existing!.history),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
