class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String bloodType;
  final String? address;
  final double? latitude;
  final double? longitude;
  final DateTime? lastDonationDate;
  final bool isEligibleToDonate;
  final String type; // Added: 'person' or 'organization'
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // New health-related fields (for person type)
  final DateTime? dateOfBirth;
  final double? height;  // in cm
  final double? weight;  // in kg
  final String? organizationId; // Added: ID of the organization if type is 'person' and associated

  // Organization-specific fields (only used when type == 'organization')
  final String? orgName;        // Organization name
  final String? licenseNo;      // Organization license number
  final String? contactPerson;   // Contact person name
  final String? organizationType; // Hospital, Blood Bank, NGO, etc.
  final String? city;           // City
  final String? state;          // State
  final int? pincode;           // Postal code

  // Donation stats (from API)
  final int totalDonations;
  final String? lastDonationText; // Human-readable like "1 hours ago"

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.bloodType,
    this.address,
    this.latitude,
    this.longitude,
    this.lastDonationDate,
    this.isEligibleToDonate = true,
    this.type = 'person', // Default to 'person'
    required this.createdAt,
    required this.updatedAt,
    this.dateOfBirth,
    this.height,
    this.weight,
    this.organizationId,
    this.orgName,
    this.licenseNo,
    this.contactPerson,
    this.organizationType,
    this.city,
    this.state,
    this.pincode,
    this.totalDonations = 0,
    this.lastDonationText,
  });

  // From JSON
  factory User.fromJson(Map<String, dynamic> json) {
    String rawType = json['type'] ?? json['role'] ?? json['userType'] ?? 'person';
    
    // Robust parsing for organizationId
    String? orgId;
    if (json['organizationId'] is String) {
      orgId = json['organizationId'];
    } else if (json['organizationId'] is Map) {
      // Handle populated organization object
      orgId = json['organizationId']['_id'] ?? json['organizationId']['id'];
    } else {
      // Try alternative keys
      orgId = json['orgId'] ?? json['organization'];
    }

    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? json['orgName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phoneNumber'] ?? json['phone'] ?? '',
      bloodType: json['bloodType'] ?? '',
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      lastDonationDate: json['lastDonationDate'] != null
          ? DateTime.parse(json['lastDonationDate'])
          : null,
      isEligibleToDonate: json['isEligibleToDonate'] ?? true,
      type: (rawType == 'individual') ? 'person' : rawType, // Normalize 'individual' to 'person'
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'])
          : null,
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      organizationId: orgId,
      orgName: json['orgName'],
      licenseNo: json['licenseNo'],
      contactPerson: json['contactPerson'],
      organizationType: json['organizationType'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'] is int ? json['pincode'] : (json['pincode'] != null ? int.tryParse(json['pincode'].toString()) : null),
      totalDonations: json['totalDonations'] is int 
          ? json['totalDonations'] 
          : (int.tryParse(json['totalDonations']?.toString() ?? '') ?? 
             (json['donationCount'] is int 
                 ? json['donationCount'] 
                 : (int.tryParse(json['donationCount']?.toString() ?? '') ?? 0))),
      lastDonationText: json['lastDonation']?.toString(),
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'bloodType': bloodType,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'lastDonationDate': lastDonationDate?.toIso8601String(),
      'isEligibleToDonate': isEligibleToDonate,
      'type': type, // Include type in JSON
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'height': height,
      'weight': weight,
      'organizationId': organizationId,
      'orgName': orgName,
      'licenseNo': licenseNo,
      'contactPerson': contactPerson,
      'organizationType': organizationType,
      'city': city,
      'state': state,
      'pincode': pincode,
      'totalDonations': totalDonations,
      'lastDonation': lastDonationText,
    };
  }

  // Copy with
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? bloodType,
    String? address,
    double? latitude,
    double? longitude,
    DateTime? lastDonationDate,
    bool? isEligibleToDonate,
    String? type,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dateOfBirth,
    double? height,
    double? weight,
    String? organizationId,
    String? orgName,
    String? licenseNo,
    String? contactPerson,
    String? organizationType,
    String? city,
    String? state,
    int? pincode,
    int? totalDonations,
    String? lastDonationText,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bloodType: bloodType ?? this.bloodType,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      isEligibleToDonate: isEligibleToDonate ?? this.isEligibleToDonate,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      organizationId: organizationId ?? this.organizationId,
      orgName: orgName ?? this.orgName,
      licenseNo: licenseNo ?? this.licenseNo,
      contactPerson: contactPerson ?? this.contactPerson,
      organizationType: organizationType ?? this.organizationType,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      totalDonations: totalDonations ?? this.totalDonations,
      lastDonationText: lastDonationText ?? this.lastDonationText,
    );
  }

  // Helper methods
  bool get isOrganization => type == 'organization';
  bool get isPerson => type == 'person';
  bool get hasOrganization => organizationId != null && organizationId!.isNotEmpty;
  
  // Helper to get age from date of birth
  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }
}