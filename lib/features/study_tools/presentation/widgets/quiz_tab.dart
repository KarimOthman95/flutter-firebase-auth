import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/study_tool_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Quiz tab (F3.2): 5-question multiple-choice quiz with feedback & score.
class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        return switch (state.status) {
          QuizStatus.initial => StudyToolIdleView(
            note: note,
            buttonLabel: 'Generate quiz',
            description: 'Test yourself with 5 multiple-choice questions.',
            icon: Icons.quiz_outlined,
            onGenerate: () => context.read<QuizCubit>().generate(note),
          ),
          QuizStatus.loading => const StudyToolLoadingView(
            message: 'Generating quiz...',
          ),
          QuizStatus.failure => StudyToolErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: () => context.read<QuizCubit>().generate(note),
          ),
          QuizStatus.success =>
            state.isCompleted
                ? _QuizScoreView(note: note, state: state)
                : _QuizQuestionView(state: state),
        };
      },
    );
  }
}

class _QuizQuestionView extends StatelessWidget {
  const _QuizQuestionView({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    final isLast = state.currentIndex + 1 == state.questions.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          '${state.currentIndex + 1} / ${state.questions.length}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              question.question,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          question.options.length,
          (index) => _OptionTile(
            label: question.options[index],
            index: index,
            question: question,
            selectedIndex: state.selectedOptionIndex,
          ),
        ),
        if (state.hasAnsweredCurrent) ...[
          const SizedBox(height: 12),
          _ExplanationBox(
            question: question,
            selected: state.selectedOptionIndex!,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.read<QuizCubit>().nextQuestion(),
            child: Text(isLast ? 'See score' : 'Next question'),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.index,
    required this.question,
    required this.selectedIndex,
  });

  final String label;
  final int index;
  final QuizQuestion question;
  final int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final answered = selectedIndex != null;
    final isSelected = selectedIndex == index;
    final isCorrect = index == question.correctIndex;

    Color? background;
    if (answered && isCorrect) {
      background = Colors.green.withValues(alpha: 0.16);
    } else if (answered && isSelected && !isCorrect) {
      background = colorScheme.errorContainer;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onPressed: answered
            ? null
            : () => context.read<QuizCubit>().selectAnswer(index),
        child: Text(label),
      ),
    );
  }
}

class _ExplanationBox extends StatelessWidget {
  const _ExplanationBox({required this.question, required this.selected});

  final QuizQuestion question;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final isRight = selected == question.correctIndex;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isRight ? 'Correct!' : 'Incorrect',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: isRight
                    ? Colors.green.shade700
                    : Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: 4),
            Text(question.explanation),
          ],
        ),
      ),
    );
  }
}

class _QuizScoreView extends StatelessWidget {
  const _QuizScoreView({required this.note, required this.state});

  final Note note;
  final QuizState state;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${state.score}/${state.questions.length}',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 8),
            const Text('Quiz completed'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<QuizCubit>().retrySameQuiz(),
              child: const Text('Retry same quiz'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.read<QuizCubit>().generate(note),
              child: const Text('New quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
