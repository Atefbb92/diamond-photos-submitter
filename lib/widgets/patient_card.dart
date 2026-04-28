import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../services/api_client.dart';
import '../l10n/localization.dart';
import 'status_progress_bar.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const PatientCard({
    Key? key,
    required this.patient,
    required this.onTap,
  }) : super(key: key);

  String _capitalize(String text) {
    if (text.isEmpty) return 'Inconnu';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    var activeCase = patient.activeCase;
    
    String profileImageUrl = '';
    int status = 0;

    if (activeCase != null) {
      if (activeCase.clinicPhotos.isNotEmpty) {
        var facePhoto = activeCase.clinicPhotos.where((p) => p.photoType == 2).toList();
        if (facePhoto.isNotEmpty) {
          profileImageUrl = facePhoto.last.url;
        } else {
          profileImageUrl = activeCase.clinicPhotos.last.url;
        }

        if (profileImageUrl.isNotEmpty && !profileImageUrl.startsWith('http')) {
          if (!profileImageUrl.startsWith('/')) profileImageUrl = '/$profileImageUrl';
          final host = ApiClient.baseUrl.replaceAll('/api', '');
          profileImageUrl = '$host$profileImageUrl';
        }
      }
      
      String globalStat = activeCase.globalStatus.toUpperCase();
      String basicStat = activeCase.status.toUpperCase();

      if (globalStat == 'EN_PLANIFICATION') status = 1;
      else if (globalStat == 'EN_ATTENTE_DE_VALIDATION') status = 2;
      else if (globalStat == 'EN_PRODUCTION' || globalStat == 'EN_LIVRAISON') status = 3;
      else if (globalStat == 'EN_TRAITEMENT') status = 4;
      else if (globalStat == 'TRAITEMENT_TERMINE') status = 5;
    }

    final name = _capitalize(patient.lastName);
    final surname = _capitalize(patient.firstName);
    final gender = patient.genre ?? '';

    var displayName = '';
    if (name == 'Inconnu' && surname == 'Inconnu') {
      displayName = AppLocalizations.of(context).translate('patientInfoIncomplete');
    } else if (name == 'Inconnu') {
      displayName = surname;
    } else if (surname == 'Inconnu') {
      displayName = name;
    } else {
      displayName = '$name $surname';
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1, horizontal: 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey[200],
              child: ClipOval(
                child: profileImageUrl.isEmpty
                    ? Image.asset(
                  gender == 'Female'
                      ? 'assets/images/placeholder2.png'
                      : 'assets/images/placeholder2_male.png',
                  fit: BoxFit.cover,
                  width: 80,
                  height: 80,
                )
                    : Image.network(
                  profileImageUrl,
                  fit: BoxFit.cover,
                  width: 80,
                  height: 80,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/placeholder2.png',
                      fit: BoxFit.cover,
                      width: 80,
                      height: 80,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF425567),
                    ),
                  ),
                  const SizedBox(height: 8),
                  (status + 1 <= 6) ? Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 16, 0),
                    child: StatusProgressBar(status: status),
                  ) : Text(AppLocalizations.of(context).translate('archived')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
