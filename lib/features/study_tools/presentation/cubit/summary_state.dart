import 'package:equatable/equatable.dart';

enum SummaryStatus { initial, loading, success, failure }

class SummaryState extends Equatable {
  const SummaryState({
    this.status = SummaryStatus.initial,
    this.summary,
    this.summaryUpdatedAt,
    this.isNoteStale = false,
    this.errorMessage,
  });

  final SummaryStatus status;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final bool isNoteStale;
  final String? errorMessage;

  SummaryState copyWith({
    SummaryStatus? status,
    String? summary,
    DateTime? summaryUpdatedAt,
    bool? isNoteStale,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SummaryState(
      status: status ?? this.status,
      summary: summary ?? this.summary,
      summaryUpdatedAt: summaryUpdatedAt ?? this.summaryUpdatedAt,
      isNoteStale: isNoteStale ?? this.isNoteStale,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    summary,
    summaryUpdatedAt,
    isNoteStale,
    errorMessage,
  ];
}
