// A row of the Court table
class Court {
  final int? id;
  final String name;
  final String city;
  final String district;
  final double pricePerHour;

  Court({
    this.id,
    required this.name,
    required this.city,
    required this.district,
    required this.pricePerHour,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'city': city,
      'district': district,
      'price_per_hour': pricePerHour,
    };
    if (id != null) map['court_id'] = id;
    return map;
  }

  factory Court.fromMap(Map<String, dynamic> map) {
    return Court(
      id: map['court_id'] as int,
      name: map['name'] as String,
      city: map['city'] as String,
      district: map['district'] as String,
      pricePerHour: (map['price_per_hour'] as num).toDouble(),
    );
  }
}
