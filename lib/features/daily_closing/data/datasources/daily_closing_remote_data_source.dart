import '../../../../core/network/api_client.dart';
import '../models/daily_closing_preview_model.dart';
import '../models/daily_closing_record_model.dart';
import '../models/daily_closing_request_model.dart';

abstract class DailyClosingRemoteDataSource {
  Future<DailyClosingPreviewModel> getPreview({String? date});
  Future<List<DailyClosingRecordModel>> submitClosing(DailyClosingRequestModel request);
  Future<List<DailyClosingRecordModel>> getHistory();
}

class DailyClosingRemoteDataSourceImpl implements DailyClosingRemoteDataSource {
  final DailyClosingApiService apiService;

  DailyClosingRemoteDataSourceImpl(this.apiService);

  @override
  Future<DailyClosingPreviewModel> getPreview({String? date}) async {
    return await apiService.getPreview(date);
  }

  @override
  Future<List<DailyClosingRecordModel>> submitClosing(DailyClosingRequestModel request) async {
    final response = await apiService.submitClosing(request);
    return _parseRecords(response);
  }

  @override
  Future<List<DailyClosingRecordModel>> getHistory() async {
    final response = await apiService.getHistory();
    return _parseRecords(response);
  }

  List<DailyClosingRecordModel> _parseRecords(dynamic response) {
    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map(DailyClosingRecordModel.fromJson)
          .toList();
    } else if (response is Map<String, dynamic>) {
      final list = response['items'] ?? response['data'] ?? response['records'] ?? response['history'];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(DailyClosingRecordModel.fromJson)
            .toList();
      }
    }
    return [];
  }
}
