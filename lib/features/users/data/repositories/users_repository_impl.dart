import '../../../../core/error/error_handler.dart';
import '../../domain/repositories/users_repository.dart';
import '../datasources/users_remote_data_source.dart';
import '../models/create_user_request_model.dart';
import '../models/user_model.dart';

class UsersRepositoryImpl implements UsersRepository {
  final UsersRemoteDataSource remoteDataSource;

  UsersRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<UserModel>> getUsers() async {
    try {
      return await remoteDataSource.getUsers();
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<UserModel> getUserById(String userId) async {
    try {
      return await remoteDataSource.getUserById(userId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> createEmployee({
    required String username,
    required String password,
    required String fullName,
    required String role,
  }) async {
    try {
      final request = CreateUserRequestModel(
        username: username,
        password: password,
        fullName: fullName,
        role: role,
      );
      await remoteDataSource.createUser(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<void> deleteUser(String userId) async {
    try {
      await remoteDataSource.deleteUser(userId);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
