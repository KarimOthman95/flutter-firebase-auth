import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/study_tool_states.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Flashcards tab (F3.3): 8 tap-to-flip cards with swipe & prev/next controls.
class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        return switch (state.status) {
          FlashcardsStatus.initial => StudyToolIdleView(
            note: note,
            buttonLabel: 'Generate flashcards',
            description: 'Create 8 study flashcards to memorize key concepts.',
            icon: Icons.style_outlined,
            onGenerate: () => context.read<FlashcardsCubit>().generate(note),
          ),
          FlashcardsStatus.loading => const StudyToolLoadingView(
            message: 'Generating flashcards...',
          ),
          FlashcardsStatus.failure => StudyToolErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: () => context.read<FlashcardsCubit>().generate(note),
          ),
          FlashcardsStatus.success => _FlashcardsDeckView(state: state),
        };
      },
    );
  }
}

class _FlashcardsDeckView extends StatefulWidget {
  const _FlashcardsDeckView({required this.state});

  final FlashcardsState state;

  @override
  State<_FlashcardsDeckView> createState() => _FlashcardsDeckViewState();
}

class _FlashcardsDeckViewState extends State<_FlashcardsDeckView> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.state.currentIndex);
  }

  @override
  void didUpdateWidget(covariant _FlashcardsDeckView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pageController.hasClients &&
        _pageController.page?.round() != widget.state.currentIndex) {
      _pageController.animateToPage(
        widget.state.currentIndex,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final cubit = context.read<FlashcardsCubit>();
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            '${state.currentIndex + 1} / ${state.cards.length}',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: state.cards.length,
              onPageChanged: cubit.setIndex,
              itemBuilder: (context, index) => _FlipCard(
                card: state.cards[index],
                isFlipped: index == state.currentIndex && state.isFlipped,
                onTap: cubit.flipCard,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: state.currentIndex > 0 ? cubit.previousCard : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Previous'),
              ),
              OutlinedButton.icon(
                onPressed: state.currentIndex + 1 < state.cards.length
                    ? cubit.nextCard
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({
    required this.card,
    required this.isFlipped,
    required this.onTap,
  });

  final Flashcard card;
  final bool isFlipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isFlipped ? 'Answer' : 'Question',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                isFlipped ? card.back : card.front,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              Text('Tap card to flip', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
