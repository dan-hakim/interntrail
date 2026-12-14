import 'package:flutter/material.dart';

import '../models/application.dart';
import 'format.dart';
import 'status_badge.dart';
import 'status_color.dart';

/// Shows one application in the list.
class ApplicationCard extends StatelessWidget {
  const ApplicationCard(this.application, {super.key, required this.onTap});

  final Application application;
  final VoidCallback onTap;

  /// Each company keeps its own colour.
  Color get _avatarColor {
    const colors = [
      Color(0xFF3F51C5),
      Color(0xFF00897B),
      Color(0xFF8E24AA),
      Color(0xFFD81B60),
      Color(0xFF5D6D7E),
    ];
    final sum = application.company.codeUnits.fold(0, (a, b) => a + b);
    return colors[sum % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final interview = application.interviewDate;
    final showInterview = interview != null &&
        application.status == ApplicationStatus.interview;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          // A stripe in the status colour.
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: application.status.color, width: 5),
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _avatarColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  application.company.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.role,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(application.company, style: TextStyle(color: muted)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            showInterview
                                ? 'Interview ${formatDateTime(interview)}'
                                : 'Applied ${formatDate(application.dateApplied)}',
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: muted),
                          ),
                        ),
                        StatusBadge(application.status),
                      ],
                    ),
                    if (application.needsFollowUp(DateTime.now()))
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'No reply yet. Time to follow up.',
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
