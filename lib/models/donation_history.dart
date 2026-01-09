
class DonationHistory {
  final String id;
  final String userId;
  final String donationCenterId;
  final String bloodType;
  final DateTime donationDate;
  final double amount; // in milliliters
  final String status; // 'completed', 'cancelled', 'pending'
  final String? notes;

  DonationHistory({
    required this.id,
    required this.userId,
    required this.donationCenterId,
    required this.bloodType,
    required this.donationDate,
    required this.amount,
    required this.status,
    this.notes,
  });

  factory DonationHistory.fromJson(Map<String, dynamic> json) {
    return DonationHistory(
      id: json['id'] as String,
      userId: json['userId'] as String,
      donationCenterId: json['donationCenterId'] as String,
      bloodType: json['bloodType'] as String,
      donationDate: DateTime.parse(json['donationDate'] as String),
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'donationCenterId': donationCenterId,
      'bloodType': bloodType,
      'donationDate': donationDate.toIso8601String(),
      'amount': amount,
      'status': status,
      'notes': notes,
    };
  }

  DonationHistory copyWith({
    String? id,
    String? userId,
    String? donationCenterId,
    String? bloodType,
    DateTime? donationDate,
    double? amount,
    String? status,
    String? notes,
  }) {
    return DonationHistory(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      donationCenterId: donationCenterId ?? this.donationCenterId,
      bloodType: bloodType ?? this.bloodType,
      donationDate: donationDate ?? this.donationDate,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is DonationHistory &&
      other.id == id &&
      other.userId == userId &&
      other.donationCenterId == donationCenterId &&
      other.bloodType == bloodType &&
      other.donationDate == donationDate &&
      other.amount == amount &&
      other.status == status &&
      other.notes == notes;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      userId,
      donationCenterId,
      bloodType,
      donationDate,
      amount,
      status,
      notes,
    );
  }
}