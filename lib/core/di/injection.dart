import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/accounts/data/datasources/accounts_remote_data_source.dart';
import '../../features/accounts/data/repositories/accounts_repository_impl.dart';
import '../../features/accounts/domain/repositories/accounts_repository.dart';
import '../../features/accounts/domain/usecases/add_account.dart';
import '../../features/accounts/domain/usecases/deactivate_account.dart';
import '../../features/accounts/domain/usecases/delete_account.dart';
import '../../features/accounts/domain/usecases/get_account_by_id.dart';
import '../../features/accounts/domain/usecases/get_accounts.dart';
import '../../features/accounts/domain/usecases/update_account.dart';
import '../../features/accounts/presentation/cubit/accounts_cubit.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/login.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/register_manager_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/daily_closing/data/datasources/daily_closing_remote_data_source.dart';
import '../../features/daily_closing/data/repositories/daily_closing_repository_impl.dart';
import '../../features/daily_closing/domain/repositories/daily_closing_repository.dart';
import '../../features/daily_closing/domain/usecases/get_daily_closing_history.dart';
import '../../features/daily_closing/domain/usecases/get_daily_closing_preview.dart';
import '../../features/daily_closing/domain/usecases/submit_daily_closing.dart';
import '../../features/daily_closing/presentation/cubit/daily_closing_cubit.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/reports/data/datasources/reports_remote_data_source.dart';
import '../../features/reports/data/repositories/reports_repository_impl.dart';
import '../../features/reports/domain/repositories/reports_repository.dart';
import '../../features/reports/domain/usecases/get_daily_report.dart';
import '../../features/reports/domain/usecases/get_financial_summary_report.dart';
import '../../features/reports/presentation/cubit/reports_cubit.dart';
import '../../features/transactions/data/datasources/transactions_remote_data_source.dart';
import '../../features/transactions/data/repositories/transactions_repository_impl.dart';
import '../../features/transactions/domain/repositories/transactions_repository.dart';
import '../../features/transactions/domain/usecases/cancel_transaction.dart';
import '../../features/transactions/domain/usecases/create_fawry_cash_out.dart';
import '../../features/transactions/domain/usecases/create_transaction.dart';
import '../../features/transactions/domain/usecases/get_transactions.dart';
import '../../features/transactions/domain/usecases/get_transaction_details.dart';
import '../../features/transactions/presentation/cubit/transactions_cubit.dart';
import '../../features/users/data/datasources/users_remote_data_source.dart';
import '../../features/users/data/repositories/users_repository_impl.dart';
import '../../features/users/domain/repositories/users_repository.dart';
import '../../features/users/domain/usecases/create_employee_usecase.dart';
import '../../features/users/domain/usecases/get_user_by_id_usecase.dart';
import '../../features/users/domain/usecases/get_users_usecase.dart';
import '../../features/users/presentation/cubit/users_cubit.dart';
import '../localization/locale_cubit.dart';
import '../network/api_client.dart';
import '../network/dio_factory.dart';
import '../network/network_info.dart';
import '../services/local_storage_service.dart';
import '../sync/sync_coordinator.dart';

final sl = GetIt.instance;

Future<void> setupInjection() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Localization
  sl.registerLazySingleton(() => LocaleCubit(sl()));

  // Core Services
  sl.registerLazySingleton<LocalStorageService>(
    () => LocalStorageService(sl()),
  );
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // Dio & Interceptors
  sl.registerLazySingleton(
    () => DioFactory.getDio(
      localStorageService: sl(),
      onUnauthorized: () {
        if (sl.isRegistered<AuthCubit>()) {
          sl<AuthCubit>().forceUnauthenticated();
        }
      },
    ),
  );

  // Retrofit API Services
  sl.registerLazySingleton<AuthApiService>(() => AuthApiService(sl()));
  sl.registerLazySingleton<UsersApiService>(() => UsersApiService(sl()));
  sl.registerLazySingleton<AccountsApiService>(() => AccountsApiService(sl()));
  sl.registerLazySingleton<TransactionsApiService>(
    () => TransactionsApiService(sl()),
  );
  sl.registerLazySingleton<WalletTransactionsApiService>(
    () => WalletTransactionsApiService(sl()),
  );
  sl.registerLazySingleton<DailyClosingApiService>(
    () => DailyClosingApiService(sl()),
  );
  sl.registerLazySingleton<ReportsApiService>(() => ReportsApiService(sl()));

  // Features - Auth
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => RegisterManagerUseCase(sl()));
  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      loginUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      registerManagerUseCase: sl(),
      authRepository: sl(),
    ),
  );

  // Features - Users (Employee Management)
  sl.registerLazySingleton<UsersRemoteDataSource>(
    () => UsersRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<UsersRepository>(() => UsersRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateEmployeeUseCase(sl()));
  sl.registerLazySingleton(() => GetUsersUseCase(sl()));
  sl.registerLazySingleton(() => GetUserByIdUseCase(sl()));
  sl.registerFactory(
    () => UsersCubit(
      getUsersUseCase: sl(),
      getUserByIdUseCase: sl(),
      createEmployeeUseCase: sl(),
      usersRepository: sl(),
    ),
  );

  // Features - Accounts
  sl.registerLazySingleton<AccountsRemoteDataSource>(
    () => AccountsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AccountsRepository>(
    () => AccountsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetAccounts(sl()));
  sl.registerLazySingleton(() => AddAccount(sl()));
  sl.registerLazySingleton(() => UpdateAccount(sl()));
  sl.registerLazySingleton(() => DeactivateAccount(sl()));
  sl.registerLazySingleton(() => DeleteAccount(sl()));
  sl.registerLazySingleton(() => GetAccountById(sl()));
  sl.registerLazySingleton(
    () => AccountsCubit(
      getAccounts: sl(),
      addAccount: sl(),
      updateAccount: sl(),
      deactivateAccount: sl(),
      deleteAccount: sl(),
    ),
  );

  // Features - Transactions
  sl.registerLazySingleton<TransactionsRemoteDataSource>(
    () => TransactionsRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<TransactionsRepository>(
    () => TransactionsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetTransactions(sl()));
  sl.registerLazySingleton(() => GetTransactionDetails(sl()));
  sl.registerLazySingleton(() => CreateTransaction(sl()));
  sl.registerLazySingleton(() => CreateFawryCashOut(sl()));
  sl.registerLazySingleton(() => CancelTransaction(sl()));
  sl.registerLazySingleton(
    () => TransactionsCubit(
      getTransactions: sl(),
      getTransactionDetails: sl(),
      createTransaction: sl(),
      createFawryCashOut: sl(),
      cancelTransaction: sl(),
      repository: sl(),
    ),
  );

  // Features - Daily Closing
  sl.registerLazySingleton<DailyClosingRemoteDataSource>(
    () => DailyClosingRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<DailyClosingRepository>(
    () => DailyClosingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetDailyClosingPreview(sl()));
  sl.registerLazySingleton(() => SubmitDailyClosing(sl()));
  sl.registerLazySingleton(() => GetDailyClosingHistory(sl()));
  sl.registerFactory(
    () => DailyClosingCubit(
      getPreview: sl(),
      submitClosing: sl(),
      getHistory: sl(),
    ),
  );

  // Features - Reports
  sl.registerLazySingleton<ReportsRemoteDataSource>(
    () => ReportsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ReportsRepository>(
    () => ReportsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetDailyReport(sl()));
  sl.registerLazySingleton(() => GetFinancialSummaryReport(sl()));
  sl.registerFactory(() => ReportsCubit(getFinancialSummaryReport: sl()));

  // Features - Dashboard
  sl.registerLazySingleton(
    () => DashboardCubit(
      getAccounts: sl(),
      getDailyReport: sl(),
      getTransactions: sl(),
    ),
  );

  // Core Sync Coordinator
  sl.registerLazySingleton(() => SyncCoordinator());
}
