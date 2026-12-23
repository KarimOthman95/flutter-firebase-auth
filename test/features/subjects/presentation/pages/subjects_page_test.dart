import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:flutter_application_1/features/subjects/presentation/pages/subjects_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late MockWatchSubjects watchSubjects;

  setUp(() async {
    await sl.reset();
    watchSubjects = MockWatchSubjects();
    sl.registerFactory<SubjectsCubit>(
      () => SubjectsCubit(
        watchSubjects,
        MockCreateSubject(),
        MockRenameSubject(),
        MockCountSubjectNotes(),
        MockDeleteSubject(),
      ),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('renders Create your first subject button when empty', (
    tester,
  ) async {
    when(() => watchSubjects())
        .thenAnswer((_) => Stream.value(const <Subject>[]));

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));
    await tester.pump();

    expect(find.text('Create your first subject'), findsOneWidget);
  });
}
