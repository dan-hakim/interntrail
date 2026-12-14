/// The stages an application can be in.
enum ApplicationStatus {
  applied('Applied'),
  interview('Interview'),
  offer('Offer'),
  rejected('Rejected');

  const ApplicationStatus(this.label);
  final String label;
}

/// One step on the trail: the status and when it was reached.
class StatusChange {
  const StatusChange(this.status, this.date);

  final ApplicationStatus status;

  /// Null for older records where the date was never saved.
  final DateTime? date;

  Map<String, dynamic> toJson() => {
        'status': status.name,
        'date': date?.toIso8601String(),
      };

  factory StatusChange.fromJson(Map<String, dynamic> json) => StatusChange(
        ApplicationStatus.values.byName(json['status'] as String),
        _parseDate(json['date']),
      );
}

DateTime? _parseDate(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// One internship application.
class Application {
  const Application({
    required this.id,
    required this.company,
    required this.role,
    required this.dateApplied,
    this.status = ApplicationStatus.applied,
    this.notes = '',
    this.jobLink = '',
    this.interviewDate,
    this.followedUpOn,
    this.history = const [],
  });

  /// Days without a reply before we suggest following up.
  static const followUpAfterDays = 14;

  /// Unique value used to find this application when editing or deleting.
  final String id;
  final String company;
  final String role;
  final DateTime dateApplied;
  final ApplicationStatus status;
  final String notes;
  final String jobLink;
  final DateTime? interviewDate;
  final DateTime? followedUpOn;
  final List<StatusChange> history;

  /// True when there has been no reply for a while.
  bool needsFollowUp(DateTime now) {
    if (status != ApplicationStatus.applied) return false;
    final since = followedUpOn ?? dateApplied;
    // UTC dates avoid errors when clocks change.
    final days = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(since.year, since.month, since.day))
        .inDays;
    return days >= followUpAfterDays;
  }

  /// Builds the trail after a save, adding a step if the status changed.
  static List<StatusChange> updateHistory({
    required Application? previous,
    required ApplicationStatus status,
    required DateTime dateApplied,
    required DateTime today,
  }) {
    final start = StatusChange(ApplicationStatus.applied, dateApplied);
    // Going back to "Applied" means starting the trail again.
    if (status == ApplicationStatus.applied) return [start];

    final later = previous?.history.skip(1).toList() ?? <StatusChange>[];
    if (previous?.status != status) later.add(StatusChange(status, today));
    return [start, ...later];
  }

  /// Turns the object into a map so it can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'company': company,
        'role': role,
        'dateApplied': dateApplied.toIso8601String(),
        'status': status.name,
        'notes': notes,
        'jobLink': jobLink,
        'interviewDate': interviewDate?.toIso8601String(),
        'followedUpOn': followedUpOn?.toIso8601String(),
        'history': history.map((h) => h.toJson()).toList(),
      };

  /// Rebuilds the object from saved JSON, including data saved by older versions.
  factory Application.fromJson(Map<String, dynamic> json) {
    final dateApplied = DateTime.parse(json['dateApplied'] as String);
    final status = ApplicationStatus.values.byName(json['status'] as String);
    final saved = json['history'] as List<dynamic>?;

    return Application(
      id: json['id'] as String,
      company: json['company'] as String,
      role: json['role'] as String,
      dateApplied: dateApplied,
      status: status,
      notes: json['notes'] as String? ?? '',
      jobLink: json['jobLink'] as String? ?? '',
      interviewDate: _parseDate(json['interviewDate']),
      followedUpOn: _parseDate(json['followedUpOn']),
      history: saved != null && saved.isNotEmpty
          ? saved
              .map((h) => StatusChange.fromJson(h as Map<String, dynamic>))
              .toList()
          : [
              StatusChange(ApplicationStatus.applied, dateApplied),
              if (status != ApplicationStatus.applied)
                StatusChange(status, null),
            ],
    );
  }
}
