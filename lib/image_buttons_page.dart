import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:diamond_photos_submitter/camera_page.dart';
import 'package:intl/intl.dart';

class ImageButtonsPage extends StatefulWidget {
  final String patientId;

  const ImageButtonsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _ImageButtonsPageState createState() => _ImageButtonsPageState();
}

class _ImageButtonsPageState extends State<ImageButtonsPage> {
  late Future<DocumentSnapshot> _patientData;
  String patientName = '';
  String patientSurname = '';
  String patientGender = '';


  final Map<int, String> buttonTexts = {
    0: 'Profile',
    1: 'Frontale',
    2: 'Smiling',
    3: 'Upper Arch',
    4: '',
    5: 'Lower Arch',
    6: 'Right view',
    7: 'Anterior view',
    8: 'Left view',
  };

  @override
  void initState() {
    super.initState();
    _patientData = _fetchPatientData();
  }

  Future<DocumentSnapshot> _fetchPatientData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('patients')
          .doc(widget.patientId)
          .get();

      if (snapshot.exists) {
        final data = snapshot.data() as Map<String, dynamic>;
        setState(() {
          patientName = capitalize(data['name'] ?? '');
          patientSurname = capitalize(data['surname'] ?? '');
          patientGender = data['gender'] ?? '';
        });
        return snapshot;
      } else {
        throw 'Patient non trouvé';
      }
    } catch (e) {
      throw 'Erreur lors de la récupération des données : $e';
    }
  }

  String capitalize(String text) {
    if (text.isEmpty) return '';
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Future<void> _updateImage(int index, String imageUrl) async {
    try {
      await FirebaseFirestore.instance
          .collection('patients')
          .doc(widget.patientId)
          .update({'image${index + 1}': imageUrl});
      setState(() {
        _patientData = _fetchPatientData(); // Rafraîchir les données
      });
    } catch (e) {
      print('Erreur lors de la mise à jour de l\'image : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: FutureBuilder<DocumentSnapshot>(
          future: _patientData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Text('Chargement...');
            }
            if (snapshot.hasError) {
              return const Text('Erreur');
            }
            return Text(
              '$patientName $patientSurname',
              style: const TextStyle(
                color: Color(0xFF2969AC),
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2969AC)),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _patientData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Pas de données.'));
          }

          final patientData = snapshot.data!.data() as Map<String, dynamic>;

          // Vérifier si 'createdAt' est un Timestamp ou une chaîne
          var createdAt = patientData['createdAt'];
          String formattedDate = '';

          if (createdAt is Timestamp) {
            DateTime dateTime = createdAt.toDate();
            formattedDate = DateFormat('d MMMM yyyy').format(dateTime);
          } else if (createdAt is String) {
            DateTime dateTime = DateTime.parse(createdAt);
            formattedDate = DateFormat('d MMMM yyyy').format(dateTime);
          }


          String genderImage = patientGender == 'F'
              ? ''
              : '_male';

          return Container(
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
                      childAspectRatio: 3 / 4, // Rectangle (plus haut que large)
                    ),
                    padding: const EdgeInsets.all(8.0),
                    itemCount: buttonTexts.length,
                    itemBuilder: (context, index) {
                      final imageUrl = patientData['image${index + 1}'] as String?;
                      final buttonText = buttonTexts[index] ?? 'Image';

                      return GestureDetector(
                        onTap: () async {
                          if (index == 4) return;

                          final newImageUrl = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CameraPage(
                                existingImageUrl: imageUrl,
                                patientId: widget.patientId,
                                imageIndex: index + 1,
                              ),
                            ),
                          );

                          if (newImageUrl != null) {
                            await _updateImage(index, newImageUrl);
                          }
                        },
                        child: Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              // Zone d'image qui prend tout l'espace disponible
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(12),
                                    topRight: Radius.circular(12),
                                  ),
                                  child: imageUrl == null
                                      ? Image.asset(
                                    (index < 3)
                                        ? 'assets/images/placeholder${index + 1}$genderImage.png' // Application de la règle genre (male ou female)
                                        : 'assets/images/placeholder${index + 1}.png', // Pas de genre pour les autres indices
                                    fit: BoxFit.cover, // L'image couvre tout l'espace
                                    width: double.infinity, // Prend toute la largeur disponible
                                    height: double.infinity, // Prend toute la hauteur disponible
                                  )
                                      : Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover, // L'image couvre tout l'espace
                                    width: double.infinity,
                                    height: double.infinity,
                                    errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.error, color: Colors.red),
                                  ),
                                ),
                              ),
                              // Zone de texte en bas
                              if (index != 4)
                                Container(
                                  width: double.infinity, // Prend toute la largeur disponible
                                  padding: const EdgeInsets.all(8.0),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF0070AE),
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(12),
                                      bottomRight: Radius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    buttonText,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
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
          );
        },
      ),
    );
  }
}
