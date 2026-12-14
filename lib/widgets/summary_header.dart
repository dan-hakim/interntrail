import 'package:flutter/material.dart';

import '../models/application.dart';

/// The gradient card at the top of the list.
class SummaryHeader extends StatelessWidget {
  const SummaryHeader(this.applications, {super.key});

  final List<Application> applications;

  int _count(ApplicationStatus status) =>
      applications.where((a) => a.status == status).length;

  String get _message {
    if (_count(ApplicationStatus.offer) > 0) return 'You have an offer!';
    if (_count(ApplicationStatus.interview) > 0) {
      return 'Interview time. Prepare well.';
    }
    return 'Keep going, one step at a time.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        // Same colours as the app icon.
        gradient: const LinearGradient(
          colors: [Color(0xFF3F51C5), Color(0xFF6A2C7F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x443949AB),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFFC233)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              _figure('${applications.length}', 'Applications'),
              _figure('${_count(ApplicationStatus.interview)}', 'Interviews'),
              _figure('${_count(ApplicationStatus.offer)}', 'Offers'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _figure(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
