import 'package:flutter/material.dart';

import '../models/application.dart';
import '../services/application_storage.dart';
import '../services/csv_export.dart';
import '../widgets/application_card.dart';
import '../widgets/summary_header.dart';
import 'application_form_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = ApplicationStorage();
  List<Application> _applications = [];
  bool _loading = true;
  bool _loadFailed = false;
  String _query = '';
  ApplicationStatus? _filter; // null means "All"

  /// Applications that match both the search text and the selected status.
  List<Application> get _visible {
    final query = _query.trim().toLowerCase();
    return _applications.where((a) {
      final matchesStatus = _filter == null || a.status == _filter;
      final matchesQuery = a.company.toLowerCase().contains(query) ||
          a.role.toLowerCase().contains(query);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await _storage.load();
      if (!mounted) return;
      setState(() {
        _applications = saved;
        _sort();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  /// Newest applications first.
  void _sort() {
    _applications.sort((a, b) => b.dateApplied.compareTo(a.dateApplied));
  }

  Future<void> _openForm([Application? existing]) async {
    final result = await Navigator.push<FormResult>(
      context,
      MaterialPageRoute(
        builder: (_) => ApplicationFormScreen(existing: existing),
      ),
    );
    // Null means the user went back without saving.
    if (result == null || !mounted) return;

    setState(() {
      if (existing != null) {
        _applications.removeWhere((a) => a.id == existing.id);
      }
      final saved = result.application;
      if (saved != null) _applications.add(saved);
      _sort();
    });

    try {
      await _storage.save(_applications);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your changes')),
      );
    }
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return const Center(child: Text('Could not load your applications'));
    }
    if (_applications.isEmpty) {
      final colors = Theme.of(context).colorScheme;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Icon(Icons.route_rounded, size: 88, color: colors.primary),
            Text('Start your trail',
                style: Theme.of(context).textTheme.headlineSmall),
            const Text('Tap Add to record your first application.'),
          ],
        ),
      );
    }
    final visible = _visible;
    return Column(
      children: [
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          SummaryHeader(_applications),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Search company or role',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 8,
            children: [
              _filterChip('All', null),
              for (final status in ApplicationStatus.values)
                _filterChip(status.label, status),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('No matching applications'))
              : ListView.builder(
                  // Extra space so the Add button does not hide a card.
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final application = visible[index];
                    return ApplicationCard(
                      application,
                      onTap: () => _openForm(application),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, ApplicationStatus? status) {
    final count = status == null
        ? _applications.length
        : _applications.where((a) => a.status == status).length;
    return ChoiceChip(
      label: Text('$label $count'),
      showCheckmark: false,
      selected: _filter == status,
      onSelected: (_) => setState(() => _filter = status),
    );
  }

  void _openDashboard() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DashboardScreen(applications: _applications),
      ),
    );
  }

  Future<void> _export() async {
    try {
      await shareCsv(_applications);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not export your applications')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text.rich(
          TextSpan(
            children: [
              const TextSpan(
                text: 'Intern ',
                style: TextStyle(fontWeight: FontWeight.w300),
              ),
              TextSpan(
                text: 'Trail',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          style: const TextStyle(fontSize: 26, letterSpacing: 0.5),
        ),
        actions: [
          IconButton(
            tooltip: 'Export to CSV',
            icon: const Icon(Icons.ios_share),
            onPressed: _applications.isEmpty ? null : _export,
          ),
          IconButton(
            tooltip: 'Dashboard',
            icon: const Icon(Icons.bar_chart),
            onPressed: _loading || _loadFailed ? null : _openDashboard,
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
      // Hidden until loading succeeds, so saved data is never overwritten.
      floatingActionButton: _loading || _loadFailed
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
    );
  }
}
