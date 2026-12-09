# PadelPoint - Padel Court Booking App

A Flutter app for booking padel courts online. Players find a court, pick a date and time, choose how to pay, and manage their bookings. Admins manage courts and confirm or cancel bookings. All data is stored in a local SQLite database on the phone.

## Team members

| Name | Student ID | Part of the app |
|---|---|---|
| _Member 1_ | | Database: `models/`, `services/database_helper.dart` |
| _Member 2_ | | Login, register, profile screens |
| _Member 3_ | | Courts list, court details, search |
| _Member 4_ | | Booking screen, my bookings, booking details |
| _Member 5_ | | Admin screens: manage courts, court form, all bookings |

(Suggested split so every member has their own commits. Change it to match your team.)

## How to run

You need the Flutter SDK (`flutter doctor` should show no errors for Android) and an Android emulator or phone.

1. Open a terminal **inside this `padel_point` folder**.
2. Create the Android/iOS platform folders (only the first time). This does not touch the `lib/` code:
   ```
   flutter create --project-name padel_point --platforms android,ios .
   ```
3. Download the packages:
   ```
   flutter pub get
   ```
4. Start an emulator (or plug in a phone) and run:
   ```
   flutter run
   ```
5. To build the APK for submission:
   ```
   flutter build apk --release
   ```
   The APK is at `build/app/outputs/flutter-apk/app-release.apk`.

In VS Code or Android Studio you can also open this folder and press Run (F5) after steps 2 and 3.

Note: `sqflite` works on Android and iOS only, so run it on an emulator or phone, not on Chrome or Windows.

## Test accounts (created on first launch)

| Role | Email | Password |
|---|---|---|
| Admin | ahmed.samir@example.com | pass123 |
| Player | omar.khaled@example.com | pass123 |
| Player | sara.mostafa@example.com | pass123 |

New players can create an account from the Register screen.

## Project structure

```
lib/
├── main.dart                  <- entry point, theme and named routes
├── models/                    <- data classes (one per table)
│   ├── user.dart
│   ├── court.dart
│   ├── reservation.dart
│   └── payment.dart
├── services/
│   ├── database_helper.dart   <- creates the tables, all CRUD queries
│   ├── session.dart           <- the logged-in user
│   └── format_helper.dart     <- date / time / price formatting
├── theme/app_colors.dart      <- brand colours
├── screens/                   <- one file per screen
└── widgets/                   <- reusable pieces (cards, chips, dialogs, empty state)
```

## Design

The login, admin login, booking and admin dashboard screens follow the team's PadelPoint Figma designs (green brand, EGP prices), adapted from desktop to phone size.

## Database (SQLite)

Same 4 tables as `court_booking_db.sql`:

- **User** (user_id PK, name, phone, email, password, role)
- **Court** (court_id PK, name, city, district, price_per_hour)
- **Reservation** (reservation_id PK, court_id FK, user_id FK, date, S_Time, E_Time, status, total_price)
- **Payment** (payment_id PK, reservation_id FK, amount, method)

Relationships:
- One-to-many: User → Reservation, Court → Reservation, Reservation → Payment
- Many-to-many (bonus): User ↔ Court through Reservation

## Screens and navigation

```
Player Login ──► Register
  │      └──► Admin Login
  │                 │
  ├─ Player ──► [Bottom Nav]  Courts ──► Court Details ──► Book a Court
  │                           My Bookings ──► Booking Details
  │                           Profile
  │
  └─ Admin ───► [Bottom Nav]  Dashboard ──► Booking Details
                              Manage Courts ──► Add / Edit Court
                              All Bookings ──► Booking Details
                              Profile
```

## How the app meets the requirements

| Requirement | Where |
|---|---|
| 3+ tables with PK / FK | `database_helper.dart` → `_createDB` (4 tables) |
| One-to-many / many-to-many | Reservation links User and Court |
| Full CRUD on 2 tables | **Court**: add, list, edit, delete (admin). **Reservation**: book, list, cancel/confirm, delete |
| Search / filter | Search courts by name, city or district. Filter bookings by status (admin) |
| Input validation | Every form has validators. Booking checks date, times, minimum 1 hour, past time and double booking |
| 4+ screens | 14 screens |
| Navigation pattern | Bottom Navigation Bar (player and admin) |
| Back button | Works on every screen. Back on another tab returns to the first tab |
| Passing data | Court → Court Details → Booking, Booking → Booking Details (route arguments) |
| State on rotation / background | StatefulWidget state is kept by Flutter |
| Lists | `ListView.builder` for courts and bookings |
| Consistent design | Brand colours in `theme/app_colors.dart`, one theme in `main.dart`, screens based on the team's Figma designs |
| Success / error messages | Green / red SnackBars |
| Confirm before delete | `showDeleteDialog` before deleting a court or a booking |
| Empty state | `EmptyState` widget on every list |
