import '../../data/models/daily_closing_record_model.dart';
import '../repositories/daily_closing_repository.dart';

class SubmitDailyClosing {
  final DailyClosingRepository repository;

  SubmitDailyClosing(this.repository);

  Future<List<DailyClosingRecordModel>> call({
    required String date,
    required double actualCashBalance,
    String? notes,
  }) async {
    return await repository.submitClosing(
      date: date,
      actualCashBalance: actualCashBalance,
      notes: notes,
    );
  }
}
