import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:async';
import 'api_client.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final _logoutController = StreamController<void>.broadcast();

  Stream<void> get onLogout => _logoutController.stream;
  
  Future<bool> login(String email, String password) async {
    try {
      // L'endpoint better-auth est souvent /api/auth/sign-in/email
      final response = await ApiClient().dio.post('/auth/sign-in/email', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        // Better Auth renvoie le token (selon config custom). 
        final token = response.data['token']; 
        
        // Ou via cookie "set-cookie" better-auth.session_token
        final cookies = response.headers.map['set-cookie'];
        String? sessionToken;
        if (cookies != null) {
          for (var c in cookies) {
            if (c.contains('better-auth.session_token')) {
              sessionToken = c.split(';')[0].split('=')[1];
              break;
            }
          }
        }
        
        if (token != null) {
          await _storage.write(key: 'jwt', value: token);
        } else if (sessionToken != null) {
          await _storage.write(key: 'jwt', value: sessionToken);
        } else {
          // Fallback, pour forcer un état loggué lors de dev
          await _storage.write(key: 'jwt', value: 'dummy-token-si-cookie-only');
        }
        
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur de connexion (AuthService): $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
        await ApiClient().dio.post('/auth/sign-out', data: {});
    } catch (e) {
        print('Erreur déconnexion réseau: $e');
    }
    await _storage.delete(key: 'jwt'); 
    _logoutController.add(null);
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: 'jwt');
    return token != null;
  }

  Future<String?> getCurrentUserId() async {
    // Dans better-auth, /api/auth/get-session retourne la session active
    try {
      final response = await ApiClient().dio.get('/auth/get-session');
      if (response.statusCode == 200 && response.data != null) {
         // get-session retourne typiquement { session: {...}, user: { id: "...", ... } }
         if (response.data['user'] != null) {
            return response.data['user']['id']; 
         }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> deleteAccount(String userId) async {
    try {
      final response = await ApiClient().dio.post(
        '/trpc/users.deleteAccount',
        queryParameters: {'batch': 1},
        data: {
          '0': {'json': {'userId': userId}}
        },
      );
      
      if (response.statusCode == 200) {
        await logout(); // Déconnexion locale après suppression
        return true;
      }
      return false;
    } catch (e) {
      print('Erreur lors de la suppression du compte: $e');
      return false;
    }
  }
}
