import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockSummarizeNote summarizeNote;

  final note = Note(id: 'n1', subjectId: 's1', title: 'OS', content: 'A' * 200);

  setUpAll(() {
    registerFallbackValue(note);
  });

  setUp(() {
    summarizeNote = MockSummarizeNote();
  });

  group('SummaryCubit', () {
    test('loadFromNote sets stale flag when updatedAt > summaryUpdatedAt', () {
      final cubit = SummaryCubit(summarizeNote);
      final staleNote = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'OS',
        content: 'A' * 200,
        summary: '- Old summary',
        summaryUpdatedAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 2),
      );

      cubit.loadFromNote(staleNote);

      expect(cubit.state.status, SummaryStatus.success);
      expect(cubit.state.summary, '- Old summary');
      expect(cubit.state.isNoteStale, isTrue);
      cubit.close();
    });

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, success] when SummarizeNote succeeds',
      build: () {
        when(() => summarizeNote(note))
            .thenAnswer((_) async => '- Point 1\n- Point 2');
        return SummaryCubit(summarizeNote);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        isA<SummaryState>()
            .having((s) => s.status, 'status', SummaryStatus.success)
            .having((s) => s.summary, 'summary', '- Point 1\n- Point 2')
            .having((s) => s.isNoteStale, 'isNoteStale', false),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'emits [loading, failure] when SummarizeNote throws AiFailure',
      build: () {
        when(
          () => summarizeNote(note),
        ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));
        return SummaryCubit(summarizeNote);
      },
      act: (cubit) => cubit.generate(note),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        const SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );
  });
}
