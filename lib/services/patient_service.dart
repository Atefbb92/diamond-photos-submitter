import 'dart:convert';
import 'package:dio/dio.dart';
import 'api_client.dart';

import '../models/patient.dart';

class PatientService {
  final Dio dio = ApiClient().dio;

  Future<List<Patient>> getMyPatients(String doctorId) async {
    try {
      final input = jsonEncode({"0": {"doctorId": doctorId}});
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final response = await dio.get('/trpc/doctors.getMyPatients?batch=1&cb=$cacheBuster&input=${Uri.encodeComponent(input)}');
      
      final data = response.data[0]['result']['data'] as List<dynamic>? ?? [];
      return data.map((json) => Patient.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      if (e is DioException) {
        print("Erreur getMyPatients (Dio): ${e.response?.statusCode} - ${e.response?.data}");
      } else {
        print("Erreur getMyPatients: $e");
      }
      return [];
    }
  }

  Future<Map<String, dynamic>?> createDraft(String firstName, String lastName, String? dateOfBirth, String? genre, String doctorId) async {
    try {
      final body = {
        "0": {
            "firstName": firstName,
            "lastName": lastName,
            "dateOfBirth": dateOfBirth,
            "genre": genre,
            "doctorId": doctorId,
        }
      };
      
      final response = await dio.post('/trpc/patients.createDraft?batch=1', data: body);
      return response.data[0]['result']['data'];
    } catch (e) {
      print("Erreur createDraft: $e");
      return null;
    }
  }
}
