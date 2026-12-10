import '../models/user.dart';

// Keeps the user who is logged in right now, so every screen can read it
class Session {
  static User? currentUser;
}
