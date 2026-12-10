import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/court.dart';
import '../models/payment.dart';
import '../models/reservation.dart';
import '../models/user.dart';
import 'format_helper.dart';

// All the database work of the app is in this one class.
// It creates the 4 tables (same as court_booking_db.sql) and runs the CRUD queries.
class DatabaseHelper {
  // Only one instance of the database is used in the whole app
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('padel_point.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // SQLite turns foreign keys off by default, so we turn them on
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  // Runs only the first time the app is opened
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE User (
        user_id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name      TEXT NOT NULL,
        phone     TEXT UNIQUE,
        email     TEXT UNIQUE NOT NULL,
        password  TEXT NOT NULL,
        role      TEXT NOT NULL CHECK (role IN ('player', 'admin'))
      )
    ''');

    await db.execute('''
      CREATE TABLE Court (
        court_id        INTEGER PRIMARY KEY AUTOINCREMENT,
        name            TEXT NOT NULL,
        city            TEXT NOT NULL,
        district        TEXT NOT NULL,
        price_per_hour  REAL NOT NULL CHECK (price_per_hour > 0)
      )
    ''');

    // One-to-many: one User has many Reservations, one Court has many Reservations
    await db.execute('''
      CREATE TABLE Reservation (
        reservation_id  INTEGER PRIMARY KEY AUTOINCREMENT,
        court_id        INTEGER NOT NULL,
        user_id         INTEGER NOT NULL,
        date            TEXT NOT NULL,
        S_Time          TEXT NOT NULL,
        E_Time          TEXT NOT NULL,
        status          TEXT DEFAULT 'pending'
                        CHECK (status IN ('pending', 'confirmed', 'cancelled')),
        total_price     REAL,
        CHECK (E_Time > S_Time),
        FOREIGN KEY (court_id) REFERENCES Court(court_id)
          ON UPDATE CASCADE ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES User(user_id)
          ON UPDATE CASCADE ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE Payment (
        payment_id      INTEGER PRIMARY KEY AUTOINCREMENT,
        reservation_id  INTEGER NOT NULL,
        amount          REAL NOT NULL,
        method          TEXT NOT NULL CHECK (method IN ('cash', 'credit', 'wallet')),
        FOREIGN KEY (reservation_id) REFERENCES Reservation(reservation_id)
          ON UPDATE CASCADE ON DELETE CASCADE
      )
    ''');

    await _insertSampleData(db);
  }

  // Same sample data as the SQL file, so the app is not empty on first run
  Future<void> _insertSampleData(Database db) async {
    await db.execute('''
      INSERT INTO User (name, phone, email, password, role) VALUES
      ('Omar Khaled',  '01099988877', 'omar.khaled@example.com',  'pass123', 'player'),
      ('Sara Mostafa', '01155667788', 'sara.mostafa@example.com', 'pass123', 'player'),
      ('Youssef Adel', '01299887766', 'youssef.adel@example.com', 'pass123', 'player'),
      ('Ahmed Samir',  '01033445566', 'ahmed.samir@example.com',  'pass123', 'admin')
    ''');

    await db.execute('''
      INSERT INTO Court (name, city, district, price_per_hour) VALUES
      ('Court A', 'Cairo',      'Nasr City', 150),
      ('Court B', 'Giza',       'Dokki',     120),
      ('Court C', 'Alexandria', 'Smouha',    180)
    ''');

    await db.execute('''
      INSERT INTO Reservation (court_id, user_id, date, S_Time, E_Time, status, total_price) VALUES
      (1, 1, '2025-12-05', '14:00', '16:00', 'confirmed', 300),
      (2, 2, '2025-12-06', '10:00', '11:00', 'cancelled', 120),
      (3, 1, '2025-12-07', '18:00', '20:00', 'confirmed', 360)
    ''');

    await db.execute('''
      INSERT INTO Payment (reservation_id, amount, method) VALUES
      (1, 300, 'credit'),
      (3, 360, 'wallet')
    ''');
  }

  // ======================= USER =======================

  // Returns the user if email, password and role match, otherwise null
  Future<User?> login(String email, String password, String role) async {
    final db = await database;
    final result = await db.query(
      'User',
      where: 'email = ? AND password = ? AND role = ?',
      whereArgs: [email.trim(), password, role],
    );
    if (result.isEmpty) return null;
    return User.fromMap(result.first);
  }

  Future<bool> emailExists(String email) async {
    final db = await database;
    final result =
        await db.query('User', where: 'email = ?', whereArgs: [email.trim()]);
    return result.isNotEmpty;
  }

  // exceptUserId lets a user keep their own phone number when editing the profile
  Future<bool> phoneExists(String phone, {int? exceptUserId}) async {
    final db = await database;
    final result = await db.query(
      'User',
      where: 'phone = ? AND user_id != ?',
      whereArgs: [phone.trim(), exceptUserId ?? -1],
    );
    return result.isNotEmpty;
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('User', user.toMap());
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('User', user.toMap(),
        where: 'user_id = ?', whereArgs: [user.id]);
  }

  // ======================= COURT (full CRUD) =======================

  // Search: matches the name, city or district. Empty search returns all courts.
  Future<List<Court>> getCourts({String search = ''}) async {
    final db = await database;
    final result = await db.query(
      'Court',
      where: 'name LIKE ? OR city LIKE ? OR district LIKE ?',
      whereArgs: ['%$search%', '%$search%', '%$search%'],
      orderBy: 'price_per_hour ASC',
    );
    return result.map((map) => Court.fromMap(map)).toList();
  }

  Future<int> insertCourt(Court court) async {
    final db = await database;
    return await db.insert('Court', court.toMap());
  }

  Future<int> updateCourt(Court court) async {
    final db = await database;
    return await db.update('Court', court.toMap(),
        where: 'court_id = ?', whereArgs: [court.id]);
  }

  // ON DELETE CASCADE also deletes the court's reservations and payments
  Future<int> deleteCourt(int courtId) async {
    final db = await database;
    return await db
        .delete('Court', where: 'court_id = ?', whereArgs: [courtId]);
  }

  // ======================= RESERVATION (full CRUD) =======================

  // INNER JOIN to get the user name and court name with each reservation
  static const String _reservationQuery = '''
    SELECT r.*, u.name AS user_name, c.name AS court_name
    FROM Reservation r
    INNER JOIN User u  ON r.user_id  = u.user_id
    INNER JOIN Court c ON r.court_id = c.court_id
  ''';

  // A court is free if no active booking on the same day overlaps the new time
  Future<bool> isCourtAvailable(
      int courtId, String date, String startTime, String endTime) async {
    final db = await database;
    final result = await db.query(
      'Reservation',
      where: "court_id = ? AND date = ? AND status != 'cancelled' "
          'AND S_Time < ? AND E_Time > ?',
      whereArgs: [courtId, date, endTime, startTime],
    );
    return result.isEmpty;
  }

  // Start and end times already taken on this court and day (for the time slots)
  Future<List<Map<String, dynamic>>> getBookedTimes(
      int courtId, String date) async {
    final db = await database;
    return await db.query(
      'Reservation',
      columns: ['S_Time', 'E_Time'],
      where: "court_id = ? AND date = ? AND status != 'cancelled'",
      whereArgs: [courtId, date],
    );
  }

  // Saves the reservation and its payment together (both or nothing)
  Future<int> insertReservation(
      Reservation reservation, String paymentMethod) async {
    final db = await database;
    return await db.transaction((txn) async {
      final reservationId =
          await txn.insert('Reservation', reservation.toMap());
      final payment = Payment(
        reservationId: reservationId,
        amount: reservation.totalPrice,
        method: paymentMethod,
      );
      await txn.insert('Payment', payment.toMap());
      return reservationId;
    });
  }

  // The bookings of one player, newest first
  Future<List<Reservation>> getUserReservations(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      '$_reservationQuery WHERE r.user_id = ? ORDER BY r.date DESC, r.S_Time DESC',
      [userId],
    );
    return result.map((map) => Reservation.fromMap(map)).toList();
  }

  // All bookings for the admin. Filter by status, or 'all'
  Future<List<Reservation>> getAllReservations({String status = 'all'}) async {
    final db = await database;
    final List<Map<String, dynamic>> result;
    if (status == 'all') {
      result = await db.rawQuery(
          '$_reservationQuery ORDER BY r.date DESC, r.S_Time DESC');
    } else {
      result = await db.rawQuery(
        '$_reservationQuery WHERE r.status = ? ORDER BY r.date DESC, r.S_Time DESC',
        [status],
      );
    }
    return result.map((map) => Reservation.fromMap(map)).toList();
  }

  Future<int> updateReservationStatus(int reservationId, String status) async {
    final db = await database;
    return await db.update(
      'Reservation',
      {'status': status},
      where: 'reservation_id = ?',
      whereArgs: [reservationId],
    );
  }

  // ON DELETE CASCADE also deletes the payment of this reservation
  Future<int> deleteReservation(int reservationId) async {
    final db = await database;
    return await db.delete('Reservation',
        where: 'reservation_id = ?', whereArgs: [reservationId]);
  }

  // ======================= PAYMENT =======================

  Future<Payment?> getPayment(int reservationId) async {
    final db = await database;
    final result = await db.query('Payment',
        where: 'reservation_id = ?', whereArgs: [reservationId]);
    if (result.isEmpty) return null;
    return Payment.fromMap(result.first);
  }

  // ======================= STATS =======================

  // Small helper: runs a COUNT / SUM query and returns the number
  Future<num> _number(String sql, [List<Object?> args = const []]) async {
    final db = await database;
    final result = await db.rawQuery(sql, args);
    return (result.first.values.first as num?) ?? 0;
  }

  // Numbers shown on the login screen
  Future<Map<String, num>> getLoginStats() async {
    return {
      'courts': await _number('SELECT COUNT(*) FROM Court'),
      'cities': await _number('SELECT COUNT(DISTINCT city) FROM Court'),
      'bookings': await _number('SELECT COUNT(*) FROM Reservation'),
    };
  }

  // Numbers shown on the admin dashboard
  Future<Map<String, num>> getDashboardStats() async {
    final today = formatDate(DateTime.now());
    return {
      'bookingsToday': await _number(
          'SELECT COUNT(*) FROM Reservation WHERE date = ?', [today]),
      'revenue': await _number('''
        SELECT SUM(p.amount) FROM Payment p
        INNER JOIN Reservation r ON p.reservation_id = r.reservation_id
        WHERE r.status != 'cancelled'
      '''),
      'players':
          await _number("SELECT COUNT(*) FROM User WHERE role = 'player'"),
      'courts': await _number('SELECT COUNT(*) FROM Court'),
      'pending': await _number(
          "SELECT COUNT(*) FROM Reservation WHERE status = 'pending'"),
    };
  }
}
