# Scheduva

**Scheduva** (*Smart Public Service Scheduling*) is a modern Flutter application designed with a government-services theme (navy blue, white, and light blue) to help citizens discover government schemes, follow application guides, track deadlines on an interactive calendar, manage tasks, and organize required documents.

---

## Features

- **Onboarding & Authentication**
  - Animated Splash Screen with automatic session restoration.
  - Welcome Screen with branding, highlights, Login, Register, and Guest access.
  - Registration with full validation (name, username, email, phone, password, confirm password) and duplicate account prevention.
  - Login with Remember Me, Forgot Password dialog, and password visibility toggles.
  - Persistent SQLite user storage with per-user random salt + SHA-256 password hashing.
  - Session persistence, restoration, and secure logout/clearing.
- **Dashboard & Discovery**
  - Personalized Home Dashboard with welcome banner, quick actions, 8 scheme categories (*Education, Agriculture, Healthcare, Employment, Women Welfare, Senior Citizens, Housing, Financial Assistance*), featured schemes, and upcoming deadlines.
  - Browsable Government Schemes list with category filter chips and reusable cards.
  - Scheme Details screen with overview, eligibility, benefits, required documents, application procedure, important dates, and official links.
- **Application Guidance & Calendar**
  - Interactive Application Guide with progress bar, eligibility summary, required documents checklist, and step-by-step instructions.
  - Interactive Government Scheme Calendar with monthly navigation and color-coded dots for opening, closing, renewal, and milestone dates.
  - Personal Calendar Events (`My Events`) with persistent add, edit, delete, date/time pickers, and category selection.
- **Tasks, Notifications & Analytics**
  - `My Tasks` with priority (*Low, Medium, High*), status (*Pending, In Progress, Completed*), overdue detection, completion percentage progress bar, and upcoming deadlines.
  - In-app Notifications with unread badge counter, mark-as-read, mark-all-read, and delete.
  - Favourites & Documents screen with saved schemes tab and persistent document readiness checklist.
  - Government References page with official portals, department websites, application links, and public service resources.
  - Global Search across schemes and app services.
  - Analytics Dashboard with KPI cards, custom bar chart, and completion progress indicators.

---

## Technologies Used

- **Flutter** & **Dart** (Material 3)
- **Provider** — state management
- **sqflite** & **path** — persistent SQLite database
- **crypto** — SHA-256 salted password hashing
- **shared_preferences** — local key-value storage for sessions, events, tasks, favourites, and documents
- **intl** — date and time formatting
- **uuid** — unique ID generation

---

## Project Architecture

```text
lib/
├── core/
│   ├── constants/      # App-wide constants (AppConstants)
│   └── theme/          # Color palette (AppColors) and Material 3 themes (AppTheme)
├── models/             # Data models (UserAccount, GovernmentScheme, ScheduleItem, TaskItem, AppNotification)
├── providers/          # State management (Session, Schedule, Task, Notification, FavouritesDocuments)
├── repositories/       # Data access layer (AuthRepository, ScheduleRepository, TaskRepository)
├── routing/            # Centralized route names & generator (AppRoutes, AppRouter)
├── screens/            # All application screens
├── services/           # Business logic (AuthenticationService, ScheduleService, SchemeService)
├── storage/            # Persistence helpers (AppDatabase SQLite, LocalStorage)
├── widgets/            # Reusable UI components (SchemeCard, ScheduleCard, SummaryCard)
└── main.dart           # App entry point and MultiProvider setup
```

---

## Database & Storage

### SQLite (`scheduva.db` — table `users`)
| Column | Type | Constraints |
|---|---|---|
| `id` | `TEXT` | `PRIMARY KEY` |
| `name` | `TEXT` | `NOT NULL` |
| `username` | `TEXT` | `NOT NULL UNIQUE COLLATE NOCASE` |
| `email` | `TEXT` | `NOT NULL UNIQUE COLLATE NOCASE` |
| `phone` | `TEXT` | `NOT NULL` |
| `password_hash` | `TEXT` | `NOT NULL` |
| `password_salt` | `TEXT` | `NOT NULL` |
| `created_at` | `TEXT` | `NOT NULL` |

### LocalStorage (`SharedPreferences` keys)
- `scheduva_session_user_id` — active session user ID
- `scheduva_remembered_username` — saved username when *Remember Me* is checked
- `scheduva_schedule_items` — personal calendar events
- `scheduva_tasks` — user tasks
- `scheduva_favourite_schemes` — saved scheme IDs
- `scheduva_documents_checklist` — document readiness checklist

---

## Technical Flow

```text
SplashScreen
   └─► SessionProvider.restoreSession()
         ├─► Valid session ─► HomeScreen (Dashboard)
         └─► No session    ─► WelcomeScreen
                                ├─► LoginScreen    ─► AuthenticationService.login()    ─► HomeScreen
                                ├─► RegisterScreen ─► AuthenticationService.register() ─► HomeScreen
                                └─► Guest          ─────────────────────────────────────► HomeScreen

HomeScreen
   ├─► SearchScreen          (global scheme & service search)
   ├─► AnalyticsScreen       (charts, KPIs, progress bars)
   ├─► NotificationsScreen   (deadline, event & task alerts)
   ├─► CategorySchemesScreen ─► SchemeDetailsScreen ─► ApplicationGuideScreen
   ├─► FavouritesDocumentsScreen
   ├─► CalendarScreen / MyEventsScreen
   ├─► MyTasksScreen
   └─► GovernmentReferencesScreen
```

---

## Getting Started

1. Ensure the **Flutter SDK** is installed and on your `PATH`.
2. Install dependencies:
   ```powershell
   cd c:\mobileapp\scheduva
   flutter pub get
   ```
3. Format, analyze, and test:
   ```powershell
   dart format lib test
   flutter analyze
   flutter test
   ```
4. Run on an Android device or emulator:
   ```powershell
   flutter run
   ```
