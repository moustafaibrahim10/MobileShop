import '../../data/models/daily_closing_preview_model.dart';
import '../repositories/daily_closing_repository.dart';

class GetDailyClosingPreview {
  final DailyClosingRepository repository;

  GetDailyClosingPreview(this.repository);

  Future<DailyClosingPreviewModel> call({String? date}) async {
    return await repository.getPreview(date: date);
  }
}
