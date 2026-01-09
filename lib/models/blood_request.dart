class BloodRequest {
  final String id;
  final String patientName;
  final String bloodType;
  final String hospital;
  final String? hospitalAddress;
  final String location;
  final String urgency; // critical | urgent | normal
  final String status; // active | fulfilled | expired
  final DateTime createdAt;
  final DateTime? neededAt;
  final int unitsNeeded;
  final String? notes;
  final String? contactNumber;
  final double? distance; // Distance in km, calculated locally or returned by backend

  BloodRequest({
    required this.id,
    required this.patientName,
    required this.bloodType,
    required this.hospital,
    this.hospitalAddress,
    required this.location,
    required this.urgency,
    required this.status,
    required this.createdAt,
    this.neededAt,
    this.unitsNeeded = 1,
    this.notes,
    this.contactNumber,
    this.distance,
  });

  factory BloodRequest.fromJson(Map<String, dynamic> json) {
    // print("BloodRequest.fromJson: $json"); // Commented out to reduce noise, enable if needed
    String safeString(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is Map) return '';
      return value.toString();
    }

    String pickFirstString(Map<String, dynamic> src, List<String> keys, [String fallback = '']) {
      for (final k in keys) {
        if (src.containsKey(k) && src[k] != null) {
          final v = src[k];
          if (v is String) return v;
          if (v is Map && v['name'] != null) return v['name'].toString();
          return v.toString();
        }
      }
      return fallback;
    }

    // patient name: try multiple common keys and nested shapes
    final patient = pickFirstString(json, ['patientName', 'patient_name', 'patient', 'requesterName', 'requester_name', 'requester', 'name']);

    // hospital name/title
    final hospitalName = pickFirstString(json, ['hospital', 'hospitalName', 'hospital_name', 'hospitalTitle', 'hospital_name']);

    // hospital address: try multiple keys including generic 'address' or location string
    String hospitalAddr = '';
    if (json.containsKey('hospitalAddress') && json['hospitalAddress'] != null) {
      hospitalAddr = json['hospitalAddress'].toString();
    } else if (json.containsKey('hospital_address') && json['hospital_address'] != null) {
      hospitalAddr = json['hospital_address'].toString();
    } else if (json.containsKey('address') && json['address'] != null) {
      hospitalAddr = json['address'].toString();
    } else if (json.containsKey('location') && json['location'] is String) {
      hospitalAddr = json['location'];
    }

    return BloodRequest(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      patientName: patient,
      bloodType: safeString(json['bloodType'] ?? json['blood_group'] ?? json['bloodGroup']),
      hospital: hospitalName,
      hospitalAddress: hospitalAddr,
      location: safeString(json['location']),
      urgency: safeString(json['urgency']).isEmpty ? 'normal' : safeString(json['urgency']),
      status: safeString(json['status']).isEmpty ? 'active' : safeString(json['status']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? json['created_at']?.toString() ?? '') ?? DateTime.now(),
      neededAt: json['neededAt'] != null
          ? DateTime.tryParse(json['neededAt'].toString())
          : (json['needed_at'] != null ? DateTime.tryParse(json['needed_at'].toString()) : null),
      unitsNeeded: int.tryParse(json['units']?.toString() ?? json['unitsNeeded']?.toString() ?? '1') ?? 1,
      notes: json['notes']?.toString() ?? json['note']?.toString(),
      contactNumber: json['phoneNumber']?.toString() ?? json['contactNumber']?.toString() ?? json['phone']?.toString(),
      distance: json['distance'] != null ? double.tryParse(json['distance'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientName': patientName,
        'bloodType': bloodType,
        'hospital': hospital,
      if (hospitalAddress != null) 'hospitalAddress': hospitalAddress,
        'location': location,
        'urgency': urgency,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        if (neededAt != null) 'neededAt': neededAt!.toIso8601String(),
        'units': unitsNeeded,
        if (notes != null) 'notes': notes,
        if (contactNumber != null) 'phoneNumber': contactNumber,
        if (distance != null) 'distance': distance,
      };
}
