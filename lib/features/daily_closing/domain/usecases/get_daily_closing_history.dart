import '../../data/models/daily_closing_record_model.dart';
import '../repositories/daily_closing_repository.dart';

class GetDailyClosingHistory {
  final DailyClosingRepository repository;

  GetDailyClosingHistory(this.repository);

  Future<List<DailyClosingRecordModel>> call() async {
    return await repository.getHistory();
  }
}
