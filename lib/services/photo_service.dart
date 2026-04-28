import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'api_client.dart';

import '../models/clinic_photo.dart';

class PhotoService {
  final Dio dio = ApiClient().dio;

  Future<String?> uploadPhoto(Uint8List bytes, String fileName, String doctorId, String caseId) async {
    try {
      FormData formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
        'path': 'clinic-photos/$doctorId/$caseId'
      });

      // Attention au baseUrl qui est /api
      final response = await dio.post('/upload', data: formData); 
      
      if (response.data['success'] == true) {
        return response.data['url'];
      }
      return null;
    } catch (e) {
      print("Erreur uploadPhoto R2: $e");
      return null;
    }
  }

  Future<bool> registerPhotoInDb(String caseId, String doctorId, int photoType, String url) async {
    try {
      final body = {
        "0": {
            "caseId": caseId,
            "doctorId": doctorId,
            "photoType": photoType,
            "url": url,
        }
      };
      
      await dio.post('/trpc/clinicPhoto.upload?batch=1', data: body);
      return true;
    } catch (e) {
      print("Erreur registerPhotoInDb: $e");
      return false;
    }
  }

  Future<List<ClinicPhoto>> getPhotosByCase(String caseId) async {
    try {
      final input = jsonEncode({"0": {"caseId": caseId}});
      final response = await dio.get('/trpc/clinicPhoto.getByCase?batch=1&input=${Uri.encodeComponent(input)}');
      
      final data = response.data[0]['result']['data'] as List<dynamic>? ?? [];
      return data.map((json) => ClinicPhoto.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print("Erreur getPhotosByCase: $e");
      return [];
    }
  }
}

