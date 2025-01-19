import 'package:diamond_photos_submitter/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AddPatient extends StatefulWidget {
  final VoidCallback onSuccess;

  AddPatient({required this.onSuccess});

  @override
  _AddPatientState createState() => _AddPatientState();
}

class _AddPatientState extends State<AddPatient> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  int? _age;
  String? _genderError; // Variable pour stocker le message d'erreur pour le genre

  // Validation des champs
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un nom.';
    }
    return null;
  }

  String? _validateSurname(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez entrer un prénom.';
    }
    return null;
  }

  String? _validateDateOfBirth(DateTime? value) {
    if (value == null) {
      return 'Veuillez choisir une date de naissance.';
    }
    return null;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.darkBlueDiamond,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dateOfBirth) {
      setState(() {
        _dateOfBirth = picked;
        _age = DateTime.now().year - picked.year;
        if (DateTime.now().isBefore(DateTime(picked.year, picked.month, picked.day))) {
          _age = _age! - 1;
        }
      });
    }
  }

  Future<void> _submitForm() async {
    setState(() {
      _genderError = _gender == null ? 'Veuillez sélectionner un genre.' : null;
    });

    if (_formKey.currentState!.validate() && _genderError == null) {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucun utilisateur connecté')),
        );
        return;
      }

      final userId = user.uid;
      final name = _nameController.text;
      final surname = _surnameController.text;
      final dateOfBirth = _dateOfBirth;
      final gender = _gender;

      try {
        await FirebaseFirestore.instance.collection('patients').add({
          'name': name,
          'surname': surname,
          'dateOfBirth': DateFormat('yyyy-MM-dd').format(dateOfBirth!),
          'age': _age,
          'gender': gender,
          'userId': userId,
          'details': 'details du patient $name $surname',
          'createdAt': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Patient ajouté avec succès')),
        );

        widget.onSuccess();

        // Réinitialiser le formulaire
        _nameController.clear();
        _surnameController.clear();
        setState(() {
          _dateOfBirth = null;
          _age = null;
          _gender = null;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'ajout du patient')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> _genders = [
      {'label': 'Male', 'value': 'M'},
      {'label': 'Female', 'value': 'F'},
      {'label': 'Autre', 'value': 'A'},
    ];

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Nom : *', style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: 'Entrez le nom',
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: _validateName,
                            ),
                            const SizedBox(height: 16),

                            const Text('Prénom : *', style: TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              controller: _surnameController,
                              decoration: InputDecoration(
                                hintText: 'Entrez le prénom',
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: _validateSurname,
                            ),
                            const SizedBox(height: 16),

                            const Text('Date de naissance : *', style: TextStyle(fontWeight: FontWeight.bold)),
                            GestureDetector(
                              onTap: () => _selectDate(context),
                              child: AbsorbPointer(
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    hintText: _dateOfBirth != null
                                        ? DateFormat('dd-MM-yyyy').format(_dateOfBirth!)
                                        : 'JJ-MM-AAAA',
                                    filled: true,
                                    fillColor: Colors.grey[100],
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  validator: (value) => _validateDateOfBirth(_dateOfBirth),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            const Text('Genre : *', style: TextStyle(fontWeight: FontWeight.bold)),
                            Column(
                              children: _genders.map((gender) {
                                return RadioListTile<String>(
                                  title: Text(gender['label']!),
                                  value: gender['value']!,
                                  groupValue: _gender,
                                  onChanged: (value) => setState(() => _gender = value),
                                  activeColor: AppColors.darkBlueDiamond,
                                  visualDensity: VisualDensity(horizontal: 0, vertical: -4),
                                  contentPadding: EdgeInsets.all(0),
                                );
                              }).toList(),
                            ),
                            if (_genderError != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, top: 8.0),
                                child: Text(
                                  _genderError!,
                                  style: const TextStyle(color: Colors.red, fontSize: 12),
                                ),
                              ),
                            const SizedBox(height: 50),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppColors.darkBlueDiamond,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Ajouter Patient',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
