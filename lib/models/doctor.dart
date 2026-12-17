class Doctor {
  final int id;
  final String name;
  final String city;
  final String phone;

  const Doctor({
    required this.id,
    required this.name,
    required this.city,
    required this.phone,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as int,
      name: json['name'] as String,
      city: (json['address'] as Map<String, dynamic>)['city'] as String,
      phone: json['phone'] as String,
    );
  }
}