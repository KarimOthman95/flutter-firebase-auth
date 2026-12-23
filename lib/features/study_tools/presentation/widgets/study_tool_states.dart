import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/ai/ai_config.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';

/// Shared idle prompt view with a Generate button and short-note guard (AC1, AC2).
class StudyToolIdleView extends StatelessWidget {
  const StudyToolIdleView({
    super.key,
    required this.note,
    required this.buttonLabel,
    required this.description,
    required this.icon,
    required this.onGenerate,
  });

  final Note note;
  final String buttonLabel;
  final String description;
  final IconData icon;
  final VoidCallback onGenerate;

  bool get _isLongEnough =>
      note.content.trim().length >= AiConfig.minNoteLength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _isLongEnough ? onGenerate : null,
              icon: const Icon(Icons.auto_awesome),
              label: Text(buttonLabel),
            ),
            if (!_isLongEnough) ...[
              const SizedBox(height: 12),
              Text(
                'Write at least ${AiConfig.minNoteLength} characters to use AI tools',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shared loading indicator for AI generation.
class StudyToolLoadingView extends StatelessWidget {
  const StudyToolLoadingView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}

/// Shared error view with Retry action (AC11).
class StudyToolErrorView extends StatelessWidget {
  const StudyToolErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
