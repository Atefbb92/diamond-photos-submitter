import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:diamond_photos_submitter/camera_page.dart';
import 'providers/patient_provider.dart';
import 'providers/auth_provider.dart';
import 'models/patient.dart';
import 'services/photo_service.dart';
import 'services/api_client.dart';
import 'package:intl/intl.dart';
import 'l10n/localization.dart';
import 'utils/AppColors.dart';

class ImageButtonsPage extends StatefulWidget {
  final String patientId;

  const ImageButtonsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _ImageButtonsPageState createState() => _ImageButtonsPageState();
}

class _ImageButtonsPageState extends State<ImageButtonsPage> {
  String activeCaseId = '';
  String doctorId = '';

  @override
  void initState() {
    super.initState();
  }

  String capitalize(String text) {
    if (text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Future<void> _updateImage(int index, String imageUrl) async {
    try {
      if (activeCaseId.isNotEmpty) {
         await PhotoService().registerPhotoInDb(activeCaseId, doctorId, index + 1, imageUrl);
         final patientProvider = Provider.of<PatientProvider>(context, listen: false);
         await patientProvider.fetchPatients(doctorId);
      }
    } catch (e) {
      print('Erreur lors de la mise à jour de l\'image : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final Map<int, String> buttonTexts = {
      0: localization.translate('photoProfile'),
      1: localization.translate('photoFaceRepos'),
      2: localization.translate('photoFaceSourire'),
      3: localization.translate('photoArcadeSup'),
      4: '',
      5: localization.translate('photoArcadeInf'),
      6: localization.translate('photoOcclusionDroite'),
      7: localization.translate('photoOcclusionFront'),
      8: localization.translate('photoOcclusionGauche'),
    };

    final patientProvider = Provider.of<PatientProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    
    final patient = patientProvider.getPatientById(widget.patientId);
    doctorId = authProvider.userId ?? '';

    if (patient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: const Center(child: Text('Patient non trouvé')),
      );
    }

    final patientName = capitalize(patient.lastName);
    final patientSurname = capitalize(patient.firstName);
    final patientGender = patient.genre ?? '';
    
    var activeCase = patient.activeCase;
    if (activeCase != null) {
      activeCaseId = activeCase.id;
    }

    var createdAt = patient.createdAt;
    String formattedDate = DateFormat('d MMMM yyyy').format(createdAt);

    String genderImage = patientGender == 'Female' ? '' : '_male';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          '$patientName $patientSurname',
          style: const TextStyle(
            color: Color(0xFF2969AC),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2969AC)),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                formattedDate,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8.0,
                  mainAxisSpacing: 8.0,
                  childAspectRatio: 3 / 4,
                ),
                padding: const EdgeInsets.all(8.0),
                itemCount: buttonTexts.length,
                itemBuilder: (context, index) {
                  String? imageUrl;
                  if (activeCase != null) {
                    var match = activeCase.clinicPhotos.where((p) => p.photoType == index + 1).toList();
                    if (match.isNotEmpty) {
                      imageUrl = match.last.url;
                      if (imageUrl.startsWith('/')) {
                        final baseUrl = ApiClient.baseUrl.replaceAll('/api', '');
                        imageUrl = '$baseUrl$imageUrl';
                      }
                    }
                  }

                  final buttonText = buttonTexts[index] ?? 'Image';

                  return GestureDetector(
                    onTap: () async {
                      if (index == 4) return;

                      final newImageUrl = await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => CameraPage(
                              existingImageUrl: imageUrl,
                              caseId: activeCaseId,
                              doctorId: doctorId,
                              imageIndex: index <= 4 ? index + 1 : index,
                            ),
                        ),
                      );

                      if (newImageUrl != null) {
                        await _updateImage(index, newImageUrl);
                      }
                    },
                    child: Card(
                      color: Colors.white,
                      elevation: 8,
                      shadowColor: Colors.black12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.grey[200]!, width: 1),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: imageUrl == null || index == 4
                                  ? Image.asset(
                                      (index < 3)
                                          ? 'assets/images/placeholder${index + 1}$genderImage.png'
                                          : 'assets/images/placeholder${index + 1}.png',
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                    )
                                  : Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity,
                                      errorBuilder: (context, error, stackTrace) =>
                                          const Icon(Icons.error, color: Colors.red),
                                    ),
                            ),
                          ),
                          if (index != 4)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.blueDiamondColor.withOpacity(0.0),
                                      AppColors.blueDiamondColor.withOpacity(0.85),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(16),
                                    bottomRight: Radius.circular(16),
                                  ),
                                ),
                                child: Text(
                                  buttonText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                    shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
