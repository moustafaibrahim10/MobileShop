import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_daily_closing_history.dart';
import '../../domain/usecases/get_daily_closing_preview.dart';
import '../../domain/usecases/submit_daily_closing.dart';
import 'daily_closing_state.dart';

class DailyClosingCubit extends Cubit<DailyClosingState> {
  final GetDailyClosingPreview getPreview;
  final SubmitDailyClosing submitClosing;
  final GetDailyClosingHistory getHistory;

  DailyClosingCubit({
    required this.getPreview,
    required this.submitClosing,
    required this.getHistory,
  }) : super(DailyClosingInitial());

  Future<void> loadDailyClosingData() async {
    emit(DailyClosingLoading());
    try {
      final preview = await getPreview();
      final history = await getHistory();
      emit(DailyClosingLoaded(preview: preview, history: history.take(10).toList()));
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(DailyClosingError(msg));
    }
  }

  Future<void> submitShiftClosing({
    required String date,
    required double actualCashBalance,
    String? notes,
  }) async {
    try {
      emit(DailyClosingLoading());
      final records = await submitClosing(
        date: date,
        actualCashBalance: actualCashBalance,
        notes: notes,
      );
      emit(DailyClosingSubmittedSuccess(records));
      await loadDailyClosingData();
    } catch (e) {
      final msg = e is Failure ? e.message : e.toString();
      emit(DailyClosingError(msg));
    }
  }
}
