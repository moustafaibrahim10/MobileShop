import '../../../../core/error/error_handler.dart';
import '../../../../core/utils/jwt_decoder.dart';
import '../../domain/entities/authenticated_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/manager_register_request_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthenticatedUser> login({required String username, required String password}) async {
    try {
      final loginResponse = await remoteDataSource.login(username: username, password: password);
      final token = loginResponse.effectiveAccessToken;

      final statusStr = loginResponse.status ?? JwtDecoder.getStatus(token) ?? 'Active';

      final user = AuthenticatedUser(
        userId: loginResponse.userId ?? '',
        username: loginResponse.username ?? username,
        role: UserRole.fromString(loginResponse.role),
        status: UserStatus.fromString(statusStr),
        shopId: loginResponse.shopId ?? '',
        shopName: loginResponse.shopName ?? 'Global System',
        accessToken: token,
      );

      if (token.isNotEmpty) {
        await localDataSource.cacheSession(token: token, user: user);
      }
      return user;
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<AuthenticatedUser> registerManager({
    required String fullName,
    required String username,
    required String password,
    required String shopName,
  }) async {
    try {
      final request = ManagerRegisterRequestModel(
        fullName: fullName,
        username: username,
        password: password,
        shopName: shopName,
        role: 'ShopAdmin',
      );
      final response = await remoteDataSource.registerManager(request);
      final token = response.effectiveAccessToken;

      final statusStr = response.status ?? JwtDecoder.getStatus(token) ?? 'Pending';

      final user = AuthenticatedUser(
        userId: response.userId ?? '',
        username: response.username ?? username,
        role: UserRole.manager,
        status: UserStatus.fromString(statusStr),
        shopId: response.shopId ?? '',
        shopName: response.shopName ?? shopName,
        accessToken: token,
      );

      if (token.isNotEmpty) {
        await localDataSource.cacheSession(token: token, user: user);
      }
      return user;
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<AuthenticatedUser> getProfile() async {
    try {
      final token = await localDataSource.getAccessToken();
      if (token == null || token.isEmpty) {
        throw const FormatException('No local token found');
      }
      final profileModel = await remoteDataSource.getProfile();
      final statusStr = profileModel.status ?? JwtDecoder.getStatus(token) ?? 'Active';

      final user = AuthenticatedUser(
        userId: profileModel.userId ?? '',
        username: profileModel.username ?? '',
        role: UserRole.fromString(profileModel.role),
        status: UserStatus.fromString(statusStr),
        shopId: profileModel.shopId ?? '',
        shopName: profileModel.shopName ?? 'Global System',
        accessToken: token,
      );
      await localDataSource.cacheSession(token: token, user: user);
      return user;
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<AuthenticatedUser?> getCurrentUser() async {
    return await localDataSource.getCachedUser();
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearSession();
  }
}
