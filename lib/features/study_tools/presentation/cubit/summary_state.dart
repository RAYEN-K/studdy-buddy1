import 'package:equatable/equatable.dart';

enum SummaryStatus { idle, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.idle,
    this.summary,
    this.summaryUpdatedAt,
    this.isNoteOutdated = false,
    this.errorMessage,
  });

  final SummaryStatus status;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final bool isNoteOutdated;
  final String? errorMessage;

  SummaryState copyWith({
    SummaryStatus? status,
    String? summary,
    DateTime? summaryUpdatedAt,
    bool? isNoteOutdated,
    String? errorMessage,
  }) {
    return SummaryState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      summaryUpdatedAt: summaryUpdatedAt ?? this.summaryUpdatedAt,
      isNoteOutdated: isNoteOutdated ?? this.isNoteOutdated,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    summary,
    summaryUpdatedAt,
    isNoteOutdated,
    errorMessage,
  ];
}
