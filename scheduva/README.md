# Scheduva

A Flutter scheduling and task management app with Android support.

## Project Structure

```text
lib/
├── core/
│   ├── constants/      # App-wide constants and strings
│   └── theme/          # Material 3 light & dark themes
├── models/             # Data models (ScheduleItem)
├── providers/          # State management (ScheduleProvider)
├── repositories/       # Data access layer (ScheduleRepository)
├── routing/            # Route names and generator (AppRoutes, AppRouter)
├── screens/            # App screens (HomeScreen)
├── services/           # Domain/business logic (ScheduleService)
├── storage/            # Low-level local storage wrapper (LocalStorage)
├── widgets/            # Reusable UI components (ScheduleCard, SummaryCard)
└── main.dart           # App entry point
```

## Getting Started

1. Ensure the Flutter SDK is installed and available on your `PATH`.
2. Navigate to this directory:
   ```bash
   cd scheduva
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run on an Android device or emulator:
   ```bash
   flutter run
   ```
