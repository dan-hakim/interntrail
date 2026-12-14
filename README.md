# InternTrail

A Flutter app for tracking internship applications, from applied to offer.

\## Screenshots

<img src="screenshots/home.jpeg" width="250">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<img src="screenshots/form.jpeg" width="250">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;<img src="screenshots/dashboard.jpeg" width="250">

## Features

* Add, edit and delete applications, with notes
* Track status: Applied, Interview, Offer, Rejected
* A trail timeline showing each application's journey
* Follow-up flag after 14 days without a reply
* Save the job link, and add interviews to your calendar
* Export everything to CSV
* Search by company or role, and filter by status
* Dashboard with totals, reply rate and a breakdown by status
* Data stays on your phone and works offline
* Light and dark mode, following the phone's setting

## Tech stack

Flutter · Dart · Material 3 · shared\_preferences · url\_launcher · share\_plus

## Project structure

```
lib/
├── main.dart
├── models/     # Application data and JSON conversion
├── services/   # Saving and loading
├── screens/    # List, form and dashboard
└── widgets/    # Shared UI helpers
```

## Run it

```bash
flutter pub get
flutter run
```

Run the tests with `flutter test`. Tested on Android.

