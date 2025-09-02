class MeasurementData {
  final String id;
  final String personName;
  final double height;
  final double weight;
  final int age;
  final String gender;
  final DateTime measurementDate;
  final double bmi;
  final DateTime createdAt;

  MeasurementData({
    required this.id,
    required this.personName,
    required this.height,
    required this.weight,
    required this.age,
    required this.gender,
    required this.measurementDate,
    required this.bmi,
    required this.createdAt,
  });

  // Create from JSON
  factory MeasurementData.fromJson(Map<String, dynamic> json) {
    return MeasurementData(
      id: json['id'] as String,
      personName: json['personName'] as String,
      height: (json['height'] as num).toDouble(),
      weight: (json['weight'] as num).toDouble(),
      age: json['age'] as int,
      gender: json['gender'] as String,
      measurementDate: DateTime.parse(json['measurementDate'] as String),
      bmi: (json['bmi'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personName': personName,
      'height': height,
      'weight': weight,
      'age': age,
      'gender': gender,
      'measurementDate': measurementDate.toIso8601String(),
      'bmi': bmi,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create a copy with updated values
  MeasurementData copyWith({
    String? id,
    String? personName,
    double? height,
    double? weight,
    int? age,
    String? gender,
    DateTime? measurementDate,
    double? bmi,
    DateTime? createdAt,
  }) {
    return MeasurementData(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      measurementDate: measurementDate ?? this.measurementDate,
      bmi: bmi ?? this.bmi,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MeasurementData &&
        other.id == id &&
        other.personName == personName &&
        other.height == height &&
        other.weight == weight &&
        other.age == age &&
        other.gender == gender &&
        other.measurementDate == measurementDate &&
        other.bmi == bmi;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        personName.hashCode ^
        height.hashCode ^
        weight.hashCode ^
        age.hashCode ^
        gender.hashCode ^
        measurementDate.hashCode ^
        bmi.hashCode;
  }
}
