// A row of the Reservation table (one booking of a court by a user)
class Reservation {
  final int? id;
  final int courtId;
  final int userId;
  final String date;      // 'YYYY-MM-DD'
  final String startTime; // 'HH:MM'
  final String endTime;   // 'HH:MM'
  final String status;    // 'pending', 'confirmed' or 'cancelled'
  final double totalPrice;

  // Filled only when we JOIN with the Court and User tables
  final String? courtName;
  final String? userName;

  Reservation({
    this.id,
    required this.courtId,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.status = 'pending',
    required this.totalPrice,
    this.courtName,
    this.userName,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'court_id': courtId,
      'user_id': userId,
      'date': date,
      'S_Time': startTime,
      'E_Time': endTime,
      'status': status,
      'total_price': totalPrice,
    };
    if (id != null) map['reservation_id'] = id;
    return map;
  }

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      id: map['reservation_id'] as int,
      courtId: map['court_id'] as int,
      userId: map['user_id'] as int,
      date: map['date'] as String,
      startTime: map['S_Time'] as String,
      endTime: map['E_Time'] as String,
      status: map['status'] as String,
      totalPrice: (map['total_price'] as num).toDouble(),
      courtName: map['court_name'] as String?,
      userName: map['user_name'] as String?,
    );
  }
}
