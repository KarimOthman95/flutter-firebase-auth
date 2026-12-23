import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/delete_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/get_note.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/update_note.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  late MockGetNote getNote;
  late MockCreateNote createNote;
  late MockUpdateNote updateNote;
  late MockDeleteNote deleteNote;

  setUp(() {
    getNote = MockGetNote();
    createNote = MockCreateNote();
    updateNote = MockUpdateNote();
    deleteNote = MockDeleteNote();
  });

  NoteEditorCubit buildCubit() =>
      NoteEditorCubit(getNote, createNote, updateNote, deleteNote);

  group('NoteEditorCubit', () {
    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, saved] when createNote succeeds',
      build: () {
        when(
          () => createNote(subjectId: 's1', title: 'TCP', content: 'Handshake'),
        ).thenAnswer((_) async => 'n1');
        return buildCubit();
      },
      act: (cubit) =>
          cubit.save(subjectId: 's1', title: 'TCP', content: 'Handshake'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.saving),
        const NoteEditorState(status: NoteEditorStatus.saved),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, failure] when validation fails',
      build: () {
        when(() => createNote(subjectId: 's1', title: '', content: 'Handshake'))
            .thenThrow(const ValidationFailure('Title is required'));
        return buildCubit();
      },
      act: (cubit) =>
          cubit.save(subjectId: 's1', title: '', content: 'Handshake'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.saving),
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Title is required',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'emits [saving, failure] when repository throws NetworkFailure',
      build: () {
        when(
          () => createNote(subjectId: 's1', title: 'TCP', content: 'Handshake'),
        ).thenThrow(const NetworkFailure('No connection'));
        return buildCubit();
      },
      act: (cubit) =>
          cubit.save(subjectId: 's1', title: 'TCP', content: 'Handshake'),
      expect: () => [
        const NoteEditorState(status: NoteEditorStatus.saving),
        const NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'No connection',
        ),
      ],
    );
  });
}
