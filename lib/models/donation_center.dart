class DonationCenter {
  final String id;
  final String name;
  final String address;
  final String phone;

  DonationCenter({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
  });

  factory DonationCenter.fromJson(Map<String, dynamic> json) => DonationCenter(
        id: json['id']?.toString() ?? '',
        name: json['name'] ?? '',
        address: json['address'] ?? '',
        phone: json['phone'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'phone': phone,
      };
}
