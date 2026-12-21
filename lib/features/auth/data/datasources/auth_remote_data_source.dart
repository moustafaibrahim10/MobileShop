import '../../../../core/network/api_client.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';
import '../models/manager_register_request_model.dart';
import '../models/user_profile_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponseModel> login({required String username, required String password});
  Future<LoginResponseModel> registerManager(ManagerRegisterRequestModel request);
  Future<UserProfileModel> getProfile();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final AuthApiService authApiService;

  AuthRemoteDataSourceImpl(this.authApiService);

  @override
  Future<LoginResponseModel> login({required String username, required String password}) async {
    return await authApiService.login(
      LoginRequestModel(username: username, password: password),
    );
  }

  @override
  Future<LoginResponseModel> registerManager(ManagerRegisterRequestModel request) async {
    return await authApiService.registerManager(request);
  }

  @override
  Future<UserProfileModel> getProfile() async {
    return await authApiService.getProfile();
  }
}
