import 'package:flutter/material.dart';

import '../models/application.dart';

/// One colour per status, shared by the list and the dashboard.
extension StatusColor on ApplicationStatus {
  Color get color => switch (this) {
        ApplicationStatus.applied => Colors.blue,
        ApplicationStatus.interview => Colors.orange,
        ApplicationStatus.offer => Colors.green,
        ApplicationStatus.rejected => Colors.red,
      };
}
