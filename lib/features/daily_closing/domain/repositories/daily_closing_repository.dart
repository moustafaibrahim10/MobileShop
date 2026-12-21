import '../../data/models/daily_closing_preview_model.dart';
import '../../data/models/daily_closing_record_model.dart';

abstract class DailyClosingRepository {
  Future<DailyClosingPreviewModel> getPreview({String? date});
  Future<List<DailyClosingRecordModel>> submitClosing({
    required String date,
    required double actualCashBalance,
    String? notes,
  });
  Future<List<DailyClosingRecordModel>> getHistory();
}
