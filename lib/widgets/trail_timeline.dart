import 'package:flutter/material.dart';

import '../models/application.dart';
import 'format.dart';
import 'status_color.dart';

/// The journey of one application, drawn as dots joined by a line.
class TrailTimeline extends StatelessWidget {
  const TrailTimeline(this.history, {super.key});

  final List<StatusChange> history;

  @override
  Widget build(BuildContext context) {
    final lineColor = Theme.of(context).colorScheme.outlineVariant;

    return Column(
      children: [
        for (var i = 0; i < history.length; i++)
          SizedBox(
            height: 56,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Icon(Icons.circle, size: 18, color: history[i].status.color),
                    if (i < history.length - 1)
                      Expanded(child: Container(width: 3, color: lineColor)),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        history[i].status.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        history[i].date == null
                            ? 'Date not recorded'
                            : formatDate(history[i].date!),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
