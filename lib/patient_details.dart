import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'image_buttons_page.dart';

class PatientDetailsPage extends StatefulWidget {
  final String patientId;

  const PatientDetailsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _PatientDetailsPageState createState() => _PatientDetailsPageState();
}

class _PatientDetailsPageState extends State<PatientDetailsPage> {
  late Future<Map<String, dynamic>?> _patientDetails;

  @override
  void initState() {
    super.initState();
    _patientDetails = _fetchPatientDetails();
  }

  Future<Map<String, dynamic>?> _fetchPatientDetails() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('patients')
          .doc(widget.patientId)
          .get();

      return snapshot.data();
    } catch (e) {
      print("Erreur de récupération des données: $e");
      return null;
    }
  }

  String capitalize(String text) =>
      text.isEmpty ? '' : text[0].toUpperCase() + text.substring(1).toLowerCase();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      backgroundColor: Colors.white,
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _patientDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Patient introuvable.'));
          }

          return _buildPatientDetails(snapshot.data!);
        },
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      title: const Text(
        'Détails du patient',
        style: TextStyle(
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

  Widget _buildPatientDetails(Map<String, dynamic> patient) {
    final profileImageUrl = patient['image2']; // Image par défaut
    final name = capitalize(patient['name'] ?? '');
    final surname = capitalize(patient['surname'] ?? '');
    final gender = patient['gender']  ?? '';

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          _buildProfileImage(profileImageUrl, gender),
          const SizedBox(height: 64),
          _buildNameText(name, surname),
          const SizedBox(height: 64),
          _buildStatusImage(),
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
              gender == 'F'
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

  Widget _buildStatusImage() {
    return Center(
      child: Image.asset('assets/images/status1.png', height: 50),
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
          child: const Text(
            'Add Records',
            style: TextStyle(color: Colors.white, fontSize: 16),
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
    ).then((_) => setState(() {
      _patientDetails = _fetchPatientDetails();
    }));
  }
}
