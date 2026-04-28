class ClinicPhoto {
  final String id;
  final String caseId;
  final String? doctorId;
  final int photoType;
  final String url;
  final DateTime createdAt;

  ClinicPhoto({
    required this.id,
    required this.caseId,
    this.doctorId,
    required this.photoType,
    required this.url,
    required this.createdAt,
  });

  factory ClinicPhoto.fromJson(Map<String, dynamic> json) {
    return ClinicPhoto(
      id: json['id'] as String? ?? '',
      caseId: json['caseId'] as String? ?? '',
      doctorId: json['doctorId'] as String?,
      photoType: json['photoType'] as int? ?? 0,
      url: json['url'] as String? ?? '',
      createdAt: json['createdAt'] != null 
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'caseId': caseId,
      'doctorId': doctorId,
      'photoType': photoType,
      'url': url,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
