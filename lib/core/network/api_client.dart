// ignore_for_file: unused_import, unused_element_parameter

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../features/accounts/data/models/account_model.dart';
import '../../features/accounts/data/models/create_account_request_model.dart';
import '../../features/accounts/data/models/update_account_state_request_model.dart';
import '../../features/auth/data/models/login_request_model.dart';
import '../../features/auth/data/models/login_response_model.dart';
import '../../features/auth/data/models/manager_register_request_model.dart';
import '../../features/auth/data/models/user_profile_model.dart';
import '../../features/daily_closing/data/models/daily_closing_preview_model.dart';
import '../../features/daily_closing/data/models/daily_closing_record_model.dart';
import '../../features/daily_closing/data/models/daily_closing_request_model.dart';
import '../../features/reports/data/models/daily_report_model.dart';
import '../../features/reports/data/models/financial_summary_report_model.dart';
import '../../features/transactions/data/models/cancel_transaction_request_model.dart';
import '../../features/transactions/data/models/create_transaction_request_model.dart';
import '../../features/transactions/data/models/drawer_income_request_model.dart';
import '../../features/transactions/data/models/fawry_cash_out_request_model.dart';
import '../../features/transactions/data/models/recharge_asset_request_model.dart';
import '../../features/transactions/data/models/transaction_model.dart';
import '../../features/transactions/data/models/wallet_transaction_model.dart';
import '../../features/users/data/models/create_user_request_model.dart';
import '../../features/users/data/models/user_model.dart';
import 'api_constants.dart';

part 'api_client.g.dart';

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AuthApiService {
  factory AuthApiService(Dio dio, {String baseUrl}) = _AuthApiService;

  @POST(ApiConstants.login)
  Future<LoginResponseModel> login(
    @Body() LoginRequestModel request,
  );

  @POST(ApiConstants.register)
  Future<LoginResponseModel> registerManager(
    @Body() ManagerRegisterRequestModel request,
  );

  @GET(ApiConstants.me)
  Future<UserProfileModel> getProfile();
}
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class UsersApiService {
  factory UsersApiService(Dio dio, {String baseUrl}) = _UsersApiService;

  @GET(ApiConstants.users)
  Future<dynamic> getUsers();

  @GET('${ApiConstants.users}/{userId}')
  Future<UserModel> getUserById(
    @Path('userId') String userId,
  );

  @POST(ApiConstants.users)
  Future<void> createUser(
    @Body() CreateUserRequestModel request,
  );

  @DELETE('${ApiConstants.users}/{userId}')
  Future<void> deleteUser(
    @Path('userId') String userId,
  );
}

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class AccountsApiService {
  factory AccountsApiService(Dio dio, {String baseUrl}) = _AccountsApiService;

  @GET(ApiConstants.accounts)
  Future<dynamic> getAccounts();

  @POST(ApiConstants.accounts)
  Future<AccountModel> createAccount(
    @Body() CreateAccountRequestModel request,
  );

  @GET('${ApiConstants.accounts}/{accountId}')
  Future<AccountModel> getAccountById(
    @Path('accountId') String accountId,
  );

  @PATCH('${ApiConstants.accounts}/{accountId}/status')
  Future<AccountModel> updateAccountState(
    @Path('accountId') String accountId,
    @Body() UpdateAccountStateRequestModel request,
  );

  @DELETE('${ApiConstants.accounts}/{accountId}')
  Future<void> deleteAccount(
    @Path('accountId') String accountId,
  );
}

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class TransactionsApiService {
  factory TransactionsApiService(Dio dio, {String baseUrl}) = _TransactionsApiService;

  @GET(ApiConstants.transactions)
  Future<dynamic> getTransactions({
    @Query('pageNumber') int pageNumber = 1,
    @Query('pageSize') int pageSize = 50,
  });

  @GET('${ApiConstants.transactions}/{transactionId}')
  Future<TransactionModel> getTransactionById(
    @Path('transactionId') String transactionId,
  );

  @POST(ApiConstants.transactions)
  Future<TransactionModel> createTransaction(
    @Body() CreateTransactionRequestModel request,
  );

  @POST('${ApiConstants.transactions}/fawry-cash-out')
  Future<TransactionModel> createFawryCashOut(
    @Body() FawryCashOutRequestModel request,
  );

  @POST(ApiConstants.drawerIncome)
  Future<TransactionModel> createDrawerIncome(
    @Body() DrawerIncomeRequestModel request,
  );

  @POST(ApiConstants.rechargeAsset)
  Future<TransactionModel> rechargeAsset(
    @Body() RechargeAssetRequestModel request,
  );

  @POST('${ApiConstants.transactions}/{transactionId}/cancel')
  Future<TransactionModel> cancelTransaction(
    @Path('transactionId') String transactionId,
    @Body() CancelTransactionRequestModel request,
  );
}

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class WalletTransactionsApiService {
  factory WalletTransactionsApiService(Dio dio, {String baseUrl}) = _WalletTransactionsApiService;

  @GET(ApiConstants.walletTransactionsSearch)
  Future<List<WalletTransactionModel>> searchWalletTransactions(
    @Query('searchTerm') String searchTerm,
  );
}

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class DailyClosingApiService {
  factory DailyClosingApiService(Dio dio, {String baseUrl}) = _DailyClosingApiService;

  @GET(ApiConstants.dailyClosingPreview)
  Future<DailyClosingPreviewModel> getPreview(
    @Query('date') String? date,
  );

  @POST(ApiConstants.dailyClosing)
  Future<dynamic> submitClosing(
    @Body() DailyClosingRequestModel request,
  );

  @GET(ApiConstants.dailyClosingHistory)
  Future<dynamic> getHistory();
}

@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class ReportsApiService {
  factory ReportsApiService(Dio dio, {String baseUrl}) = _ReportsApiService;

  @GET(ApiConstants.reportsDaily)
  Future<DailyReportModel> getDailyReport(
    @Query('date') String? date,
  );

  @GET(ApiConstants.reportsSummary)
  Future<FinancialSummaryReportModel> getSummaryReport(
    @Query('startDate') String? startDate,
    @Query('endDate') String? endDate,
  );
}
