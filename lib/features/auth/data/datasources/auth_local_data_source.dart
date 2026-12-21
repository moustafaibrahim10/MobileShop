import 'dart:convert';
import '../../../../core/services/local_storage_service.dart';
import '../../domain/entities/authenticated_user.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheSession({required String token, required AuthenticatedUser user});
  Future<String?> getAccessToken();
  Future<AuthenticatedUser?> getCachedUser();
  Future<void> clearSession();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final LocalStorageService localStorageService;

  static const String keyToken = 'access_token';
  static const String keyUserSession = 'user_session_data';

  AuthLocalDataSourceImpl(this.localStorageService);

  @override
  Future<void> cacheSession({required String token, required AuthenticatedUser user}) async {
    await localStorageService.setString(keyToken, token);
    final userMap = {
      'userId': user.userId,
      'username': user.username,
      'role': user.role.name,
      'status': user.status.name,
      'shopId': user.shopId,
      'shopName': user.shopName,
      'accessToken': token,
    };
    await localStorageService.setString(keyUserSession, jsonEncode(userMap));
  }

  @override
  Future<String?> getAccessToken() async {
    return localStorageService.getString(keyToken);
  }

  @override
  Future<AuthenticatedUser?> getCachedUser() async {
    final jsonStr = localStorageService.getString(keyUserSession);
    final token = localStorageService.getString(keyToken);
    if (jsonStr != null && jsonStr.isNotEmpty && token != null && token.isNotEmpty) {
      try {
        final map = jsonDecode(jsonStr);
        return AuthenticatedUser(
          userId: map['userId'] ?? '',
          username: map['username'] ?? '',
          role: UserRole.fromString(map['role']),
          status: UserStatus.fromString(map['status']),
          shopId: map['shopId'] ?? '',
          shopName: map['shopName'] ?? '',
          accessToken: token,
        );
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> clearSession() async {
    await localStorageService.remove(keyToken);
    await localStorageService.remove(keyUserSession);
  }
}
