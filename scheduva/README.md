# Scheduva

A Flutter scheduling and task management app with Android support.

## Project Structure

```text
lib/
├── core/
│   ├── constants/      # App-wide constants and strings
│   └── theme/          # Material 3 light & dark themes
├── models/             # Data models (e.g., ScheduleItem)
├── providers/          # State management (Provider)
├── screens/            # App screens (HomeScreen)
├── services/           # Local storage / API services
├── widgets/            # Reusable UI components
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
