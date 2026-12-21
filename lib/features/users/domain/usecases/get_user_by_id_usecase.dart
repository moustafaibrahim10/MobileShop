import '../../data/models/user_model.dart';
import '../repositories/users_repository.dart';

class GetUserByIdUseCase {
  final UsersRepository repository;

  GetUserByIdUseCase(this.repository);

  Future<UserModel> call(String userId) async {
    return await repository.getUserById(userId);
  }
}
