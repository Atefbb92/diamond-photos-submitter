import 'package:diamond_photos_submitter/utils/AppColors.dart';
import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'services/patient_service.dart';
import 'package:intl/intl.dart';
import 'l10n/localization.dart';

class AddPatient extends StatefulWidget {
  final void Function(String patientId) onSuccess;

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
  String? _genderError;
  bool _isSubmitting = false;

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
      _isSubmitting = true;
    });

    if (_formKey.currentState!.validate() && _genderError == null) {
      final userId = await AuthService().getCurrentUserId();
      if (userId == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucun utilisateur connecté')),
        );
        return;
      }

      final name = _nameController.text;
      final surname = _surnameController.text;
      final dateOfBirth = _dateOfBirth;
      final gender = _gender;

      try {
        final dobStr = DateFormat('yyyy-MM-dd').format(dateOfBirth!);
        final response = await PatientService().createDraft(
            surname, // prénom
            name,    // nom
            dobStr,  // DOB
            gender,  // genre
            userId   // doctorId
        );

        if (!mounted) return;

        if (response != null && response['patient'] != null) {
          final patientId = response['patient']['id'];

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).translate('patientAddSuccess'))),
          );

          widget.onSuccess(patientId);

          _nameController.clear();
          _surnameController.clear();
          setState(() {
            _dateOfBirth = null;
            _age = null;
            _gender = null;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erreur lors de l\'ajout du patient')),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'ajout du patient')),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
      }
    } else {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final List<Map<String, String>> _genders = [
      {'label': localization.translate('male'), 'value': 'Male'},
      {'label': localization.translate('female'), 'value': 'Female'},
      {'label': 'Autre', 'value': 'Autre'},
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
                            Text('${localization.translate('lastName')} : *', style: const TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: localization.translate('lastName'),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) => value == null || value.isEmpty ? localization.translate('fillRequiredFields') : null,
                            ),
                            const SizedBox(height: 16),

                            Text('${localization.translate('firstName')} : *', style: const TextStyle(fontWeight: FontWeight.bold)),
                            TextFormField(
                              controller: _surnameController,
                              decoration: InputDecoration(
                                hintText: localization.translate('firstName'),
                                filled: true,
                                fillColor: Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: (value) => value == null || value.isEmpty ? localization.translate('fillRequiredFields') : null,
                            ),
                            const SizedBox(height: 16),

                            Text('${localization.translate('dob')} : *', style: const TextStyle(fontWeight: FontWeight.bold)),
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

                            Text('${localization.translate('gender')} : *', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Row(
                              children: _genders.map((gender) {
                                final isSelected = _gender == gender['value'];
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                                    child: InkWell(
                                      onTap: () => setState(() => _gender = gender['value']),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        decoration: BoxDecoration(
                                          color: isSelected ? AppColors.darkBlueDiamond : Colors.white,
                                          border: Border.all(
                                            color: isSelected ? AppColors.darkBlueDiamond : Colors.grey[300]!,
                                            width: 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                          child: Text(
                                            gender['label']!,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : Colors.grey[800],
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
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
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 54),
                  backgroundColor: AppColors.darkBlueDiamond,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting 
                    ? const SizedBox(
                        height: 24, 
                        width: 24, 
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      )
                    : Text(
                        localization.translate('nextStep'),
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
