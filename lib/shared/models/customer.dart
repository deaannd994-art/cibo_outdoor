class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.totalRentals,
    required this.statusLabel,
    this.joinedLabel = 'Agu 2025',
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final int totalRentals;
  final String statusLabel;
  final String joinedLabel;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'CO';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Customer copyWith({
    String? name,
    String? phone,
    String? email,
    int? totalRentals,
    String? statusLabel,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      totalRentals: totalRentals ?? this.totalRentals,
      statusLabel: statusLabel ?? this.statusLabel,
      joinedLabel: joinedLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'totalRentals': totalRentals,
        'statusLabel': statusLabel,
        'joinedLabel': joinedLabel,
      };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
        id: json['id'] as String,
        name: json['name'] as String,
        phone: json['phone'] as String,
        email: json['email'] as String,
        totalRentals: json['totalRentals'] as int,
        statusLabel: json['statusLabel'] as String,
        joinedLabel: (json['joinedLabel'] as String?) ?? 'Agu 2025',
      );
}
