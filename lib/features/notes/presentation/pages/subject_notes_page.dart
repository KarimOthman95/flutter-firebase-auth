import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/notes_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Notes list screen for a subject (`/subjects/:subjectId`) (F2).
class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({
    super.key,
    required this.subjectId,
    this.subjectName,
  });

  final String subjectId;
  final String? subjectName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>()..start(subjectId),
      child: _SubjectNotesView(
        subjectId: subjectId,
        subjectName: subjectName ?? 'Notes',
      ),
    );
  }
}

class _SubjectNotesView extends StatelessWidget {
  const _SubjectNotesView({required this.subjectId, required this.subjectName});

  final String subjectId;
  final String subjectName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(subjectName)),
      body: BlocBuilder<NotesCubit, NotesState>(
        builder: (context, state) {
          return switch (state.status) {
            NotesStatus.initial || NotesStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            NotesStatus.failure => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.errorMessage ?? 'Could not load notes.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () =>
                          context.read<NotesCubit>().start(subjectId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
            NotesStatus.success =>
              state.notes.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.note_alt_outlined, size: 56),
                            const SizedBox(height: 16),
                            const Text('No notes in this subject yet'),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () => context.push(
                                '/subjects/$subjectId/notes/new',
                              ),
                              child: const Text('New note'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.notes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) => _NoteTile(
                        subjectId: subjectId,
                        note: state.notes[index],
                      ),
                    ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/subjects/$subjectId/notes/new'),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.subjectId, required this.note});

  final String subjectId;
  final Note note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.content.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                note.content.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (note.updatedAt != null) ...[
              const SizedBox(height: 4),
              Text(
                _formatDate(note.updatedAt!),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
        onTap: () => context.push('/subjects/$subjectId/notes/${note.id}'),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
