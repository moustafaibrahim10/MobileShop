import '../../../../core/network/api_client.dart';
import '../models/create_user_request_model.dart';
import '../models/user_model.dart';

abstract class UsersRemoteDataSource {
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUserById(String userId);
  Future<void> createUser(CreateUserRequestModel request);
  Future<void> deleteUser(String userId);
}

class UsersRemoteDataSourceImpl implements UsersRemoteDataSource {
  final UsersApiService usersApiService;

  UsersRemoteDataSourceImpl(this.usersApiService);

  @override
  Future<List<UserModel>> getUsers() async {
    final response = await usersApiService.getUsers();
    if (response is List) {
      return response.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    } else if (response is Map<String, dynamic> && response['items'] is List) {
      final list = response['items'] as List;
      return list.map((json) => UserModel.fromJson(json as Map<String, dynamic>)).toList();
    }
    return [];
  }

  @override
  Future<UserModel> getUserById(String userId) async {
    return await usersApiService.getUserById(userId);
  }

  @override
  Future<void> createUser(CreateUserRequestModel request) async {
    await usersApiService.createUser(request);
  }

  @override
  Future<void> deleteUser(String userId) async {
    await usersApiService.deleteUser(userId);
  }
}
