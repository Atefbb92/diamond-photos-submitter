import 'package:flutter/material.dart';
import '../models/patient.dart';
import '../models/case.dart';
import '../services/patient_service.dart';
import '../services/photo_service.dart';

class PatientProvider extends ChangeNotifier {
  final PatientService _patientService = PatientService();
  final PhotoService _photoService = PhotoService();
  
  List<Patient> _patients = [];
  bool _isLoading = false;
  String _searchQuery = '';
  
  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  // Status mapping
  Map<int, int> get statusCounts {
    final counts = {0: 0, 1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    
    for (var patient in _patients) {
      int mappedStatus = 0;
      final PatientCase? activeCase = patient.activeCase;

      if (activeCase != null) {
        String globalStat = activeCase.globalStatus.toUpperCase();
        String basicStat = activeCase.status.toUpperCase();

        if (basicStat == 'BROUILLON') {
          mappedStatus = 0;
        } else if (globalStat == 'EN_PLANIFICATION') {
          mappedStatus = 1;
        } else if (globalStat == 'EN_ATTENTE_DE_VALIDATION') {
          mappedStatus = 2;
        } else if (globalStat == 'EN_PRODUCTION' || globalStat == 'EN_LIVRAISON') {
          mappedStatus = 3;
        } else if (globalStat == 'EN_TRAITEMENT') {
          mappedStatus = 4;
        } else if (globalStat == 'TRAITEMENT_TERMINE') {
          mappedStatus = 5;
        }
      } else {
        if (patient.status.toUpperCase() == 'BROUILLON') mappedStatus = 0;
      }

      if (counts.containsKey(mappedStatus)) {
        counts[mappedStatus] = counts[mappedStatus]! + 1;
      }
    }
    return counts;
  }

  // Filtered patients based on search query
  List<Patient> get filteredPatients {
    if (_searchQuery.isEmpty) return _patients;
    return _patients.where((p) {
      final query = _searchQuery.toLowerCase();
      final cleanQuery = query.replaceAll(RegExp(r'^#?dm-al-'), '').replaceAll(RegExp(r'^#'), '');
      
      final terms = query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
      final combinedName = '${p.firstName} ${p.lastName}'.toLowerCase();
      final idStr = p.id.toLowerCase();
      
      bool termsMatch = terms.isNotEmpty && terms.every((term) => combinedName.contains(term));
      
      return termsMatch || (cleanQuery.isNotEmpty && idStr.contains(cleanQuery));
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> fetchPatients(String doctorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _patients = await _patientService.getMyPatients(doctorId);
    } catch (e) {
      print('Erreur fetchPatients: $e');
      _patients = [];
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Patient? getPatientById(String id) {
    try {
      return _patients.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Patient?> createDraft(String firstName, String lastName, String? dateOfBirth, String? genre, String doctorId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final newDraftJson = await _patientService.createDraft(firstName, lastName, dateOfBirth, genre, doctorId);
      if (newDraftJson != null) {
        await fetchPatients(doctorId); // Refresh the list
        _isLoading = false;
        notifyListeners();
        
        return getPatientById(newDraftJson['id']);
      }
    } catch (e) {
      print('Erreur createDraft: $e');
    }
    
    _isLoading = false;
    notifyListeners();
    return null;
  }
}
