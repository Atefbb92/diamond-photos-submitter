import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'providers/patient_provider.dart';
import 'models/patient.dart';
import 'patient_details.dart';
import 'widgets/patient_card.dart';
import 'l10n/localization.dart';

class UserDataPage extends StatefulWidget {
  const UserDataPage({Key? key}) : super(key: key);

  @override
  UserDataPageState createState() => UserDataPageState();
}

class UserDataPageState extends State<UserDataPage> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> loadAndNavigateToPatientDetails(String patientId) async {
    try {
      final patientProvider = Provider.of<PatientProvider>(context, listen: false);
      final p = patientProvider.getPatientById(patientId);

      if (p != null) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDetailsPage(patientId: patientId),
          ),
        );
        // Refresh handled by provider if needed, but not strictly necessary here 
        // as the PatientDetailsPage could mutate and refresh.
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Le patient n'existe pas.")),
        );
      }
    } catch (e) {
      print("Erreur lors de la navigation automatique: $e");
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
        onChanged: (value) => Provider.of<PatientProvider>(context, listen: false).setSearchQuery(value),
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).translate('searchHint'),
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
    final patientProvider = Provider.of<PatientProvider>(context);
    final filteredPatients = patientProvider.filteredPatients;

    if (filteredPatients.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).translate('noPatientFound')));
    }

    return ListView.builder(
      itemCount: filteredPatients.length,
      itemBuilder: (context, index) {
        final patient = filteredPatients[index];
        return PatientCard(
          patient: patient,
          onTap: () => navigateToPatientDetails(patient.id),
        );
      },
    );
  }

  void navigateToPatientDetails(String patientId) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PatientDetailsPage(patientId: patientId),
      ),
    );
  }

}
