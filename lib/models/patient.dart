import 'case.dart';

class Patient {
  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;
  final String status;
  final String? doctorId;
  final String? genre;
  final List<PatientCase> cases;
  final DateTime createdAt;

  Patient({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
    required this.status,
    this.doctorId,
    this.genre,
    required this.cases,
    required this.createdAt,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? 'Inconnu',
      lastName: json['lastName'] as String? ?? 'Inconnu',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      status: json['status'] as String? ?? 'Brouillon',
      doctorId: json['doctorId'] as String?,
      genre: json['genre'] as String?,
      cases: (json['cases'] as List<dynamic>?)
              ?.map((e) => PatientCase.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'status': status,
      'doctorId': doctorId,
      'genre': genre,
      'cases': cases.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Helper method to get the active case (usually the first one, or most recently created)
  PatientCase? get activeCase {
    if (cases.isEmpty) return null;
    return cases.first;
  }
}
