import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'patient_details.dart';

class UserDataPage extends StatefulWidget {
  final String userId;

  const UserDataPage({Key? key, required this.userId}) : super(key: key);

  @override
  _UserDataPageState createState() => _UserDataPageState();
}

class _UserDataPageState extends State<UserDataPage> {
  String searchQuery = '';
  List<QueryDocumentSnapshot> patients = [];

  @override
  void initState() {
    super.initState();
    _fetchPatients();
  }

  Future<void> _fetchPatients() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('patients')
          .where('userId', isEqualTo: widget.userId)
          .get();
      setState(() {
        patients = snapshot.docs;
      });
    } catch (e) {
      print('Erreur lors de la récupération des patients: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Column(
          children: [
            _buildSearchBar(),
            Expanded(child: _buildPatientList()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        onChanged: (value) => setState(() => searchQuery = value),
        decoration: InputDecoration(
          labelText: 'Chercher un patient',
          labelStyle: const TextStyle(
            color: Color(0xFF0070AE),
            fontFamily: 'Roboto',
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color(0xFF0070AE),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(
              color: Color(0xFF0070AE),
              width: 1,
            ),
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset(
              'assets/images/search.png',
              width: 24,
              height: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPatientList() {
    final filteredPatients = patients.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['name'] ?? '').toString().toLowerCase();
      final surname = (data['surname'] ?? '').toString().toLowerCase();
      return name.contains(searchQuery.toLowerCase()) ||
          surname.contains(searchQuery.toLowerCase());
    }).toList();

    if (filteredPatients.isEmpty) {
      return const Center(child: Text('Aucun patient trouvé.'));
    }

    return ListView.builder(
      itemCount: filteredPatients.length,
      itemBuilder: (context, index) {
        final patientData = filteredPatients[index].data() as Map<String, dynamic>;
        final patientId = filteredPatients[index].id;
        return _buildPatientTile(patientData, patientId);
      },
    );
  }

  Widget _buildPatientTile(Map<String, dynamic> patient, String patientId) {
    final profileImageUrl = patient['image2'];
    final name = capitalize(patient['name'] ?? '');
    final surname = capitalize(patient['surname'] ?? '');
    final gender = patient['gender'] ?? '';

    var displayName = '';
    if (name == 'Inconnu' && surname == 'Inconnu') {
      displayName = 'Erreur : Le prénom et le nom sont tous deux manquants.';
    } else if (name == 'Inconnu') {
      displayName = surname;
    } else if (surname == 'Inconnu') {
      displayName = name;
    } else {
      displayName = '$name $surname';
    }

    return GestureDetector(
      onTap: () => _navigateToPatientDetails(patientId),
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
                child: profileImageUrl == null || profileImageUrl.isEmpty
                    ? Image.asset(
                  gender == 'F'
                      ? 'assets/images/placeholder2.png'
                      :'assets/images/placeholder2_male.png',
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
                  Image.asset(
                    'assets/images/status1.png',
                    height: 50,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String capitalize(String text) {
    if (text.isEmpty) return 'Inconnu';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  void _navigateToPatientDetails(String patientId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDetailsPage(patientId: patientId),
      ),
    );
    _fetchPatients(); // Rafraîchir après fermeture de la vue suivante
  }
}
