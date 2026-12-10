// A row of the Payment table (the payment of one reservation)
class Payment {
  final int? id;
  final int reservationId;
  final double amount;
  final String method; // 'cash', 'credit' or 'wallet'

  Payment({
    this.id,
    required this.reservationId,
    required this.amount,
    required this.method,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'reservation_id': reservationId,
      'amount': amount,
      'method': method,
    };
    if (id != null) map['payment_id'] = id;
    return map;
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['payment_id'] as int,
      reservationId: map['reservation_id'] as int,
      amount: (map['amount'] as num).toDouble(),
      method: map['method'] as String,
    );
  }
}
