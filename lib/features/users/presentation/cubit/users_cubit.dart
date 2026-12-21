import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/users_repository.dart';
import '../../domain/usecases/create_employee_usecase.dart';
import '../../domain/usecases/get_user_by_id_usecase.dart';
import '../../domain/usecases/get_users_usecase.dart';
import 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final GetUsersUseCase getUsersUseCase;
  final GetUserByIdUseCase getUserByIdUseCase;
  final CreateEmployeeUseCase createEmployeeUseCase;
  final UsersRepository usersRepository;

  List<UserModel> _cachedUsers = [];
  List<UserModel> get cachedUsers => _cachedUsers;

  UsersCubit({
    required this.getUsersUseCase,
    required this.getUserByIdUseCase,
    required this.createEmployeeUseCase,
    required this.usersRepository,
  }) : super(UsersInitial());

  Future<void> loadUsers({bool isSilent = false}) async {
    if (!isSilent && state is! UsersLoaded) {
      emit(UsersLoading());
    }
    try {
      final users = await getUsersUseCase();
      _cachedUsers = users;
      emit(UsersLoaded(users));
    } catch (e) {
      if (!isSilent) {
        final msg = e is Failure ? e.message : e.toString().replaceAll('Exception: ', '');
        emit(UsersError(msg));
      }
    }
  }

  Future<UserModel?> getUserDetails(String userId) async {
    try {
      final user = await getUserByIdUseCase(userId);
      return user;
    } catch (e) {
      return null;
    }
  }

  Future<void> createEmployee({
    required String username,
    required String password,
    required String fullName,
    required String role,
  }) async {
    emit(UsersLoading());
    try {
      await createEmployeeUseCase(
        username: username,
        password: password,
        fullName: fullName,
        role: role,
      );
      emit(const UserCreatedSuccess('Employee account created successfully!'));
      await loadUsers(isSilent: true);
    } catch (e) {
      if (e is Failure) {
        emit(UsersError(e.message));
      } else {
        emit(UsersError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  Future<void> deleteUser(String userId) async {
    emit(UsersLoading());
    try {
      await usersRepository.deleteUser(userId);
      emit(const UserCreatedSuccess('تم حذف حساب الكاشير بنجاح'));
      await loadUsers();
    } catch (e) {
      if (e is Failure) {
        emit(UsersError(e.message));
      } else {
        emit(UsersError(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }
}
