import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:flutter_application_1/features/subjects/presentation/widgets/subject_form_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Subjects list screen (`/subjects`) for F2.
class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..start(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: BlocBuilder<SubjectsCubit, SubjectsState>(
        builder: (context, state) {
          return switch (state.status) {
            SubjectsStatus.initial || SubjectsStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            SubjectsStatus.failure => _SubjectsErrorView(
              message: state.errorMessage ?? 'Could not load subjects.',
              onRetry: () => context.read<SubjectsCubit>().start(),
            ),
            SubjectsStatus.success =>
              state.subjects.isEmpty
                  ? _SubjectsEmptyView(
                      onCreate: () => _openCreateSheet(context),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.subjects.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) =>
                          _SubjectTile(subject: state.subjects[index]),
                    ),
          };
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
    );
  }

  Future<void> _openCreateSheet(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showModalBottomSheet<({String name, int colorValue})>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          const SubjectFormSheet(title: 'New subject', submitLabel: 'Create'),
    );
    if (result != null) {
      await cubit.createSubject(
        name: result.name,
        colorValue: result.colorValue,
      );
    }
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(subject.colorValue),
          radius: 14,
        ),
        title: Text(subject.name),
        onTap: () =>
            context.push('/subjects/${subject.id}', extra: subject.name),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'rename') {
              _rename(context);
            } else if (value == 'delete') {
              _confirmDelete(context);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'rename', child: Text('Rename')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }

  Future<void> _rename(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showModalBottomSheet<({String name, int colorValue})>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SubjectFormSheet(
        title: 'Rename subject',
        submitLabel: 'Save',
        initialName: subject.name,
        initialColorValue: subject.colorValue,
        showColorPicker: false,
      ),
    );
    if (result != null) {
      await cubit.renameSubject(subjectId: subject.id, name: result.name);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.countNotes(subject.id);
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete subject'),
        content: Text('Delete ${subject.name} and its $count notes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.deleteSubject(subject.id);
    }
  }
}

class _SubjectsEmptyView extends StatelessWidget {
  const _SubjectsEmptyView({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.folder_open, size: 56),
            const SizedBox(height: 16),
            const Text('No subjects yet'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onCreate,
              child: const Text('Create your first subject'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectsErrorView extends StatelessWidget {
  const _SubjectsErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
