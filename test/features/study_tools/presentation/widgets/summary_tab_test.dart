import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockSummarizeNote summarizeNote;

  final shortNote = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Short note',
    content: 'Too short',
  );

  final validNote = Note(
    id: 'n2',
    subjectId: 's1',
    title: 'Valid note',
    content: 'A' * 200,
  );

  setUpAll(() {
    registerFallbackValue(shortNote);
  });

  setUp(() {
    summarizeNote = MockSummarizeNote();
  });

  Widget buildSubject(Note note, SummaryCubit cubit) {
    return MaterialApp(
      home: Scaffold(
        body: BlocProvider<SummaryCubit>.value(
          value: cubit,
          child: SummaryTab(note: note),
        ),
      ),
    );
  }

  testWidgets('disables Generate button and shows hint for short note', (
    tester,
  ) async {
    final cubit = SummaryCubit(summarizeNote);
    addTearDown(cubit.close);

    await tester.pumpWidget(buildSubject(shortNote, cubit));

    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Generate summary'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('renders loading and error states', (tester) async {
    final cubit = SummaryCubit(summarizeNote);
    addTearDown(cubit.close);

    when(() => summarizeNote(validNote))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again."));

    await tester.pumpWidget(buildSubject(validNote, cubit));

    await tester.tap(find.text('Generate summary'));
    await tester.pump();

    expect(find.text("AI couldn't generate this. Try again."), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
