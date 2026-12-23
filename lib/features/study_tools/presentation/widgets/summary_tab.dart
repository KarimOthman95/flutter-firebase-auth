import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/ai/ai_config.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/study_tool_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Summary tab (F3.1, F3.4): generate, view saved summary, stale banner, regenerate.
class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        return switch (state.status) {
          SummaryStatus.initial => StudyToolIdleView(
            note: note,
            buttonLabel: 'Generate summary',
            description: 'Turn this note into 3–6 concise bullet points.',
            icon: Icons.summarize_outlined,
            onGenerate: () => context.read<SummaryCubit>().generate(note),
          ),
          SummaryStatus.loading => const StudyToolLoadingView(
            message: 'Generating summary...',
          ),
          SummaryStatus.failure => StudyToolErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: () => context.read<SummaryCubit>().generate(note),
          ),
          SummaryStatus.success => _SummaryContent(note: note, state: state),
        };
      },
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.note, required this.state});

  final Note note;
  final SummaryState state;

  @override
  Widget build(BuildContext context) {
    final canRegenerate = note.content.trim().length >= AiConfig.minNoteLength;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.isNoteStale) const _StaleSummaryBanner(),
        if (state.summaryUpdatedAt != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Updated ${_formatDate(state.summaryUpdatedAt!)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              state.summary ?? '',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: canRegenerate
              ? () => context.read<SummaryCubit>().generate(note)
              : null,
          icon: const Icon(Icons.refresh),
          label: const Text('Regenerate'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$minute';
  }
}

class _StaleSummaryBanner extends StatelessWidget {
  const _StaleSummaryBanner();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Your note changed since this summary',
              style: TextStyle(color: colorScheme.onSecondaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
