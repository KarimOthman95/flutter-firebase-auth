import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/flashcards_tab.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/quiz_tab.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/study_tool_states.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Study hub page (`/subjects/:subjectId/notes/:noteId/study`) for F3.
class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<StudyHubCubit>()..loadNote(subjectId: subjectId, noteId: noteId),
      child: BlocBuilder<StudyHubCubit, StudyHubState>(
        builder: (context, state) {
          return switch (state.status) {
            StudyHubStatus.initial || StudyHubStatus.loading => Scaffold(
              appBar: AppBar(title: const Text('Study')),
              body: const StudyToolLoadingView(message: 'Loading note...'),
            ),
            StudyHubStatus.failure => Scaffold(
              appBar: AppBar(title: const Text('Study')),
              body: StudyToolErrorView(
                message: state.errorMessage ?? 'Could not load note.',
                onRetry: () => context.read<StudyHubCubit>().loadNote(
                  subjectId: subjectId,
                  noteId: noteId,
                ),
              ),
            ),
            StudyHubStatus.success => _StudyHubTabs(note: state.note!),
          };
        },
      ),
    );
  }
}

class _StudyHubTabs extends StatelessWidget {
  const _StudyHubTabs({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SummaryCubit>()..loadFromNote(note)),
        BlocProvider(create: (_) => sl<QuizCubit>()),
        BlocProvider(create: (_) => sl<FlashcardsCubit>()),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(note.title),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Summary'),
                Tab(text: 'Quiz'),
                Tab(text: 'Flashcards'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              SummaryTab(note: note),
              QuizTab(note: note),
              FlashcardsTab(note: note),
            ],
          ),
        ),
      ),
    );
  }
}
