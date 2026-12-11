import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/usecases/summarize_note.dart';
import 'summary_state.dart';

class SummaryCubit extends Cubit<SummaryState> {
  SummaryCubit(this._summarizeNote) : super(const SummaryState());

  final SummarizeNote _summarizeNote;

  void loadFromNote(Note note) {
    final existing = note.summary?.trim();
    if (existing == null || existing.isEmpty) {
      emit(const SummaryState(status: SummaryStatus.idle));
      return;
    }

    final isOutdated =
        note.updatedAt != null &&
        note.summaryUpdatedAt != null &&
        note.updatedAt!.isAfter(note.summaryUpdatedAt!);

    emit(
      SummaryState(
        status: SummaryStatus.success,
        summary: existing,
        summaryUpdatedAt: note.summaryUpdatedAt,
        isNoteOutdated: isOutdated,
      ),
    );
  }

  Future<void> generate(Note note) async {
    emit(state.copyWith(status: SummaryStatus.loading));
    try {
      final summary = await _summarizeNote(note);
      if (isClosed) return;
      emit(
        SummaryState(
          status: SummaryStatus.success,
          summary: summary,
          summaryUpdatedAt: DateTime.now(),
          isNoteOutdated: false,
        ),
      );
    } on Failure catch (f) {
      if (isClosed) return;
      emit(
        state.copyWith(status: SummaryStatus.failure, errorMessage: f.message),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      );
    }
  }
}
