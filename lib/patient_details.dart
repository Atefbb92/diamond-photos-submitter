import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'providers/patient_provider.dart';
import 'models/patient.dart';
import 'services/api_client.dart';
import 'image_buttons_page.dart';
import 'l10n/localization.dart';
import 'widgets/status_progress_bar.dart';

class PatientDetailsPage extends StatefulWidget {
  final String patientId;

  const PatientDetailsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _PatientDetailsPageState createState() => _PatientDetailsPageState();
}

class _PatientDetailsPageState extends State<PatientDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final patientProvider = Provider.of<PatientProvider>(context);
    final patient = patientProvider.getPatientById(widget.patientId);

    return Scaffold(
      appBar: _buildAppBar(),
      backgroundColor: Colors.white,
      body: patient == null
          ? const Center(child: Text('Patient introuvable.'))
          : _buildPatientDetails(patient),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      title: Text(
        AppLocalizations.of(context).translate('patientDetailsTitle'),
        style: const TextStyle(
            color: Color(0xFF2969AC),
            fontWeight: FontWeight.bold
        ),
      ),
      leading: IconButton(
        icon: const Icon(
            Icons.arrow_back,
          color: Color(0xFF2969AC)
        ),
        onPressed: () => Navigator.pop(context),
      ),
      elevation: 0,
    );
  }

  String capitalize(String text) =>
      text.isEmpty ? '' : text[0].toUpperCase() + text.substring(1).toLowerCase();

  Widget _buildPatientDetails(Patient patient) {
    var activeCase = patient.activeCase;
    
    String profileImageUrl = '';
    int status = 0;

    if (activeCase != null) {
      var facePhoto = activeCase.clinicPhotos.where((p) => p.photoType == 2).toList();
      if (facePhoto.isNotEmpty) {
        profileImageUrl = facePhoto.last.url;
        if (profileImageUrl.startsWith('/')) {
          final baseUrl = ApiClient.baseUrl.replaceAll('/api', '');
          profileImageUrl = '$baseUrl$profileImageUrl';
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

    final name = capitalize(patient.lastName);
    final surname = capitalize(patient.firstName);
    final gender = patient.genre ?? '';

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          _buildProfileImage(profileImageUrl, gender),
          const SizedBox(height: 64),
          (name.isEmpty && surname.isEmpty)

            ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 40,
                ),
                SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    AppLocalizations.of(context).translate('missingPatientNameWarning'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          )
          : _buildNameText(name, surname),
          const SizedBox(height: 64),
          _buildStatusImage(status),
          const Spacer(),
          _buildActionButton(),
        ],
      ),
    );
  }

  Widget _buildProfileImage(String? imageUrl, String? gender) {
    final double imageSize = MediaQuery.of(context).size.width - 150;

    return CircleAvatar(
      radius: MediaQuery.of(context).size.width / 4,
      backgroundColor: Colors.blue, // Couleur de fond du cercle
      child: ClipOval(
        child: Stack(
          children: [
            // Placeholder par défaut
            Image.asset(
              gender == 'Female'
                  ? 'assets/images/placeholder2.png'
                  : 'assets/images/placeholder2_male.png', // Remplacez par votre image de placeholder
              fit: BoxFit.cover,
              width: imageSize,
              height: imageSize,
            ),
            if (imageUrl != null && imageUrl.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: imageSize,
                  height: imageSize,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      // Image chargée avec succès
                      return child;
                    }
                    // Placeholder reste visible pendant le chargement
                    return const SizedBox.shrink();
                  },
                  errorBuilder: (context, error, stackTrace) {
                    // Ne remplace pas le placeholder en cas d'erreur
                    return const SizedBox.shrink();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }


  Widget _buildNameText(String name, String surname) {
    return Center(
      child: Text(
        '$name $surname',
        style: const TextStyle(
          color: Color(0xFF425567),
          fontSize: 23,
          fontWeight: FontWeight.bold,
          fontFamily: 'Roboto',
        ),
      ),
    );
  }

  Widget _buildStatusImage(int status) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: StatusProgressBar(status: status),
    );
  }

  Widget _buildActionButton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32.0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 2 / 3,
        child: ElevatedButton(
          onPressed: _navigateToImageButtonsPage,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2969AC),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            AppLocalizations.of(context).translate('addPhotosButton'),
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }

  void _navigateToImageButtonsPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageButtonsPage(patientId: widget.patientId),
      ),
    );
  }
}
