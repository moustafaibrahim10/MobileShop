import '../../data/models/user_model.dart';

abstract class UsersRepository {
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUserById(String userId);
  Future<void> createEmployee({
    required String username,
    required String password,
    required String fullName,
    required String role,
  });
  Future<void> deleteUser(String userId);
}
