# TrustLink Attendance

A Flutter-based employee attendance tracking application powered by **Supabase** for backend services (auth, database, and real-time).

---

## Features

- **Authentication** — Email/password sign-up and sign-in via Supabase Auth
- **Check-in / Check-out** — One-tap attendance with automatic GPS capture
- **Attendance History** — Chronological list of all attendance records
- **Edit Notes** — Update notes on any attendance record
- **Delete Records** — Remove attendance entries with confirmation dialog
- **Location Tracking** — Captures latitude/longitude at check-in and check-out
- **Session Persistence** — Auth state listener auto-redirects on token expiry
- **Pull-to-Refresh** — Swipe down to reload data on both tabs

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x (Material 3) |
| State Management | Riverpod (flutter_riverpod) |
| Backend | Supabase (Auth + PostgreSQL) |
| Location | Geolocator |
| Environment | flutter_dotenv |
| Date Formatting | intl (DateFormat) |

---

## Project Structure

```
lib/
├── main.dart                          # App entry, Supabase init, auth listener
├── constant/
│   ├── app_colors.dart                # Color palette constants
│   ├── app_strings.dart               # UI string constants
│   └── supabase_constants.dart        # Table names + env variable access
├── models/
│   ├── attendance.dart                # Attendance model (fromJson / toInsertJson / copyWith)
│   └── user_profile.dart              # UserProfile model
├── providers/
│   └── service_providers.dart         # Riverpod providers for all services
├── services/
│   ├── auth_service.dart              # Sign up / sign in / sign out / fetch profile
│   ├── attendance_service.dart        # CRUD operations for attendance table
│   └── location_service.dart          # GPS permission handling + position
├── screens/
│   ├── login/
│   │   ├── login_screen.dart          # Login / Register form UI
│   │   └── login_provider.dart        # Login state management (Notifier)
│   └── home/
│       ├── home_page.dart             # Tab scaffold (Check-in + History)
│       ├── home_provider.dart         # Home state management (AsyncNotifier)
│       └── widgets/
│           ├── checkin_tab.dart        # Check-in/out UI with notes
│           ├── history_tab.dart       # Attendance record list
│           └── attendance_tile.dart   # Individual record card
├── utils/
│   └── date_formatters.dart           # Shared date/time formatting utilities
└── widgets/
    ├── primary_button.dart            # Reusable loading button
    └── app_text_field.dart            # Reusable styled text field
```

---

## Supabase Tables

### `profiles`

| Column       | Type         | Notes                        |
|-------------|-------------|------------------------------|
| `id`         | UUID (PK)    | References `auth.users.id`   |
| `email`      | text         |                              |
| `full_name`  | text         |                              |
| `created_at` | timestamptz  | Default `now()`              |
| `updated_at` | timestamptz  | Default `now()`              |

> Auto-created via a database trigger on user sign-up.

### `attendance`

| Column              | Type         | Notes                          |
|--------------------|-------------|--------------------------------|
| `id`                | UUID (PK)    | Default `gen_random_uuid()`    |
| `user_id`           | UUID (FK)    | References `profiles.id`       |
| `check_in`          | timestamptz  | Default `now()`                |
| `check_out`         | timestamptz  | Nullable — set on checkout     |
| `check_in_latitude` | float8       | Nullable                       |
| `check_in_longitude`| float8       | Nullable                       |
| `check_out_latitude`| float8       | Nullable                       |
| `check_out_longitude`| float8      | Nullable                       |
| `notes`             | text         | Nullable                       |
| `created_at`        | timestamptz  | Default `now()`                |
| `updated_at`        | timestamptz  | Default `now()`                |

---

## CRUD Operations

| Operation    | Service Method                     | Description                                  |
|-------------|-----------------------------------|----------------------------------------------|
| **Create**   | `AttendanceService.checkIn()`      | Insert new attendance with location & notes   |
| **Read**     | `fetchAll()` / `fetchActiveRecord()` | List all records / get open check-in record |
| **Update**   | `update()` / `checkOut()`          | Edit notes or record check-out time & location |
| **Delete**   | `delete()`                         | Remove an attendance record by ID             |

---

## App Flow

1. **Startup** → Load `.env`, initialize Supabase, listen for auth state changes
2. **Auth Gate** → If no active session → `LoginScreen`; otherwise → `HomePage`
3. **Login/Register** → Toggle between modes, validates email (regex) & password (≥6 chars)
4. **Home** → Two tabs via `NavigationBar` + `IndexedStack`:
   - **Check-in Tab** — Shows current status, notes input, check-in/out button with GPS
   - **History Tab** — `ListView` of `AttendanceTile` cards with edit/delete menus
5. **Session Expiry** → Auth state listener detects sign-out/token expiry → auto-redirect to login

---

## Setup

1. **Clone the repository**
2. **Create a `.env` file** in the project root:
   ```
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your-anon-key
   ```
3. **Install dependencies**:
   ```bash
   flutter pub get
   ```
4. **Run the app**:
   ```bash
   flutter run
   ```

---

## Row Level Security (RLS)

Ensure RLS is enabled on both tables with policies:

```sql
-- Profiles: users can only read/update their own profile
CREATE POLICY "Users access own profile"
  ON profiles FOR ALL
  USING (auth.uid() = id);

-- Attendance: users can only access their own records
CREATE POLICY "Users access own attendance"
  ON attendance FOR ALL
  USING (auth.uid() = user_id);
```

---

## License

This project is for evaluation/coding test purposes.
