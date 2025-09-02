class PersonalInfo {
  final String name;
  final DateTime dateOfBirth;
  final int age;
  final double weight;
  final String gender;
  final String address;
  final String? nik;
  final String? insuranceNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonalInfo({
    required this.name,
    required this.dateOfBirth,
    required this.age,
    required this.weight,
    required this.gender,
    required this.address,
    this.nik,
    this.insuranceNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create from JSON
  factory PersonalInfo.fromJson(Map<String, dynamic> json) {
    return PersonalInfo(
      name: json['name'] as String,
      dateOfBirth: DateTime.parse(json['dateOfBirth'] as String),
      age: json['age'] as int,
      weight: (json['weight'] as num).toDouble(),
      gender: json['gender'] as String,
      address: json['address'] as String,
      nik: json['nik'] as String?,
      insuranceNumber: json['insuranceNumber'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'age': age,
      'weight': weight,
      'gender': gender,
      'address': address,
      'nik': nik,
      'insuranceNumber': insuranceNumber,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create a copy with updated values
  PersonalInfo copyWith({
    String? name,
    DateTime? dateOfBirth,
    int? age,
    double? weight,
    String? gender,
    String? address,
    String? nik,
    String? insuranceNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PersonalInfo(
      name: name ?? this.name,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      nik: nik ?? this.nik,
      insuranceNumber: insuranceNumber ?? this.insuranceNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PersonalInfo &&
        other.name == name &&
        other.dateOfBirth == dateOfBirth &&
        other.age == age &&
        other.weight == weight &&
        other.gender == gender &&
        other.address == address &&
        other.nik == nik &&
        other.insuranceNumber == insuranceNumber;
  }

  @override
  int get hashCode {
    return name.hashCode ^
        dateOfBirth.hashCode ^
        age.hashCode ^
        weight.hashCode ^
        gender.hashCode ^
        address.hashCode ^
        nik.hashCode ^
        insuranceNumber.hashCode;
  }
}
