// A row of the User table (players and admins)
class User {
  final int? id;
  final String name;
  final String phone;
  final String email;
  final String password;
  final String role; // 'player' or 'admin'

  User({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.password,
    required this.role,
  });

  // Convert the object to a Map so we can save it in the database
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'role': role,
    };
    if (id != null) map['user_id'] = id;
    return map;
  }

  // Build the object from a database row
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['user_id'] as int,
      name: map['name'] as String,
      phone: (map['phone'] ?? '') as String,
      email: map['email'] as String,
      password: map['password'] as String,
      role: map['role'] as String,
    );
  }
}
