import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_service.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  final Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://127.0.0.1:3000/api'; 
  
  ApiClient._internal() : dio = Dio(BaseOptions(baseUrl: baseUrl)) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Injection du JWT (S'il existe sous forme de Bearer)
          final token = await _storage.read(key: 'jwt');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // Gestion des erreurs d'authentification
          if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
            await AuthService().logout();
          }
          return handler.next(e);
        },
      ),
    );
  }
}
