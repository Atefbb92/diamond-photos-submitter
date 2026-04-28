import 'clinic_photo.dart';

class PatientCase {
  final String id;
  final String patientId;
  final String? userId;
  final String? doctorId;
  final String status;
  final String globalStatus;
  final List<ClinicPhoto> clinicPhotos;
  final DateTime createdAt;

  PatientCase({
    required this.id,
    required this.patientId,
    this.userId,
    this.doctorId,
    required this.status,
    required this.globalStatus,
    required this.clinicPhotos,
    required this.createdAt,
  });

  factory PatientCase.fromJson(Map<String, dynamic> json) {
    return PatientCase(
      id: json['id'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      userId: json['userId'] as String?,
      doctorId: json['doctorId'] as String?,
      status: json['status'] as String? ?? 'Brouillon',
      globalStatus: json['globalStatus'] as String? ?? 'EN_PLANIFICATION',
      clinicPhotos: (json['clinicPhotos'] as List<dynamic>?)
              ?.map((e) => ClinicPhoto.fromJson(e as Map<String, dynamic>))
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
      'patientId': patientId,
      'userId': userId,
      'doctorId': doctorId,
      'status': status,
      'globalStatus': globalStatus,
      'clinicPhotos': clinicPhotos.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
