import 'package:flutter_test/flutter_test.dart';
import 'package:interntrail/models/application.dart';

void main() {
  test('an application stays the same after saving and loading', () {
    final original = Application(
      id: '1',
      company: 'Company A',
      role: 'Intern',
      dateApplied: DateTime(2026, 12, 14),
      status: ApplicationStatus.interview,
      notes: 'Bring portfolio',
    );

    final copy = Application.fromJson(original.toJson());

    expect(copy.id, original.id);
    expect(copy.company, original.company);
    expect(copy.role, original.role);
    expect(copy.dateApplied, original.dateApplied);
    expect(copy.status, original.status);
    expect(copy.notes, original.notes);
  });

  test('follow-up is suggested after 14 days without a reply', () {
    final application = Application(
      id: '1',
      company: 'Company A',
      role: 'Intern',
      dateApplied: DateTime(2026, 12, 1),
    );

    expect(application.needsFollowUp(DateTime(2026, 12, 14)), isFalse);
    expect(application.needsFollowUp(DateTime(2026, 12, 15)), isTrue);
  });

  test('a status change adds a step to the trail', () {
    final history = Application.updateHistory(
      previous: null,
      status: ApplicationStatus.interview,
      dateApplied: DateTime(2026, 12, 1),
      today: DateTime(2026, 12, 14),
    );

    expect(history.map((h) => h.status),
        [ApplicationStatus.applied, ApplicationStatus.interview]);
  });
}
