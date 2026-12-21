import '../../../../core/error/error_handler.dart';
import '../../domain/repositories/daily_closing_repository.dart';
import '../datasources/daily_closing_remote_data_source.dart';
import '../models/daily_closing_preview_model.dart';
import '../models/daily_closing_record_model.dart';
import '../models/daily_closing_request_model.dart';

class DailyClosingRepositoryImpl implements DailyClosingRepository {
  final DailyClosingRemoteDataSource remoteDataSource;

  DailyClosingRepositoryImpl(this.remoteDataSource);

  @override
  Future<DailyClosingPreviewModel> getPreview({String? date}) async {
    try {
      return await remoteDataSource.getPreview(date: date);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<List<DailyClosingRecordModel>> submitClosing({
    required String date,
    required double actualCashBalance,
    String? notes,
  }) async {
    try {
      final request = DailyClosingRequestModel(
        date: date,
        actualCashBalance: actualCashBalance,
        notes: notes,
      );
      return await remoteDataSource.submitClosing(request);
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }

  @override
  Future<List<DailyClosingRecordModel>> getHistory() async {
    try {
      return await remoteDataSource.getHistory();
    } catch (e) {
      throw ErrorHandler.handleException(e);
    }
  }
}
