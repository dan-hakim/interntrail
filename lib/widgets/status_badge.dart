import 'package:flutter/material.dart';

import '../models/application.dart';
import 'status_color.dart';

/// A small coloured label such as "Interview".
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.15),
        border: Border.all(color: status.color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status.label, style: const TextStyle(fontSize: 12)),
    );
  }
}
