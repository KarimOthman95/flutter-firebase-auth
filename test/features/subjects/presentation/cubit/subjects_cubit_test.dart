import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockCountSubjectNotes countSubjectNotes;
  late MockDeleteSubject deleteSubject;

  const subject = Subject(id: 's1', name: 'Networks', colorValue: 0xFF6750A4);

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    countSubjectNotes = MockCountSubjectNotes();
    deleteSubject = MockDeleteSubject();
  });

  SubjectsCubit buildCubit() => SubjectsCubit(
    watchSubjects,
    createSubject,
    renameSubject,
    countSubjectNotes,
    deleteSubject,
  );

  group('SubjectsCubit', () {
    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, success] when watchSubjects emits subjects',
      build: () {
        when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
        return buildCubit();
      },
      act: (cubit) => cubit.start(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        const SubjectsState(
          status: SubjectsStatus.success,
          subjects: [subject],
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'emits [loading, failure] when watchSubjects emits NetworkFailure',
      build: () {
        when(() => watchSubjects()).thenAnswer(
          (_) => Stream<List<Subject>>.error(
            const NetworkFailure('No connection'),
          ),
        );
        return buildCubit();
      },
      act: (cubit) => cubit.start(),
      expect: () => [
        const SubjectsState(status: SubjectsStatus.loading),
        const SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection',
        ),
      ],
    );
  });
}
