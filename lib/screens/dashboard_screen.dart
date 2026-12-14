import 'package:flutter/material.dart';

import '../models/application.dart';
import '../widgets/status_color.dart';
import '../widgets/status_donut.dart';

/// A summary of all applications.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.applications});

  final List<Application> applications;

  int _count(ApplicationStatus status) =>
      applications.where((a) => a.status == status).length;

  @override
  Widget build(BuildContext context) {
    final total = applications.length;
    // Anything no longer "Applied" means the company has replied.
    final replied = total - _count(ApplicationStatus.applied);
    final replyRate = total == 0 ? 0 : (replied * 100 / total).round();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  spacing: 16,
                  children: [
                    StatusDonut(applications),
                    Text('Reply rate: $replyRate%',
                        style: textTheme.titleMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('By status', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final status in ApplicationStatus.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${status.label}: ${_count(status)}'),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: total == 0 ? 0 : _count(status) / total,
                      color: status.color,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
