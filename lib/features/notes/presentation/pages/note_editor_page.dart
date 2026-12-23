import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/notes/domain/usecases/create_note.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:flutter_application_1/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Create/edit note screen (`/subjects/:subjectId/notes/new` and `/:noteId`) (F2).
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>()..load(subjectId: subjectId, noteId: noteId),
      child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String _initialTitle = '';
  String _initialContent = '';
  bool _initializedFromNote = false;

  bool get _isEditing => widget.noteId != null;

  bool get _hasUnsavedChanges =>
      _titleController.text != _initialTitle ||
      _contentController.text != _initialContent;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (!_hasUnsavedChanges) {
          if (context.mounted) context.pop();
          return;
        }
        final discard = await _confirmDiscard(context);
        if (discard && context.mounted) {
          context.pop();
        }
      },
      child: BlocConsumer<NoteEditorCubit, NoteEditorState>(
        listener: (context, state) {
          if (state.status == NoteEditorStatus.ready &&
              state.note != null &&
              !_initializedFromNote) {
            _initializedFromNote = true;
            _initialTitle = state.note!.title;
            _initialContent = state.note!.content;
            _titleController.text = _initialTitle;
            _contentController.text = _initialContent;
          } else if (state.status == NoteEditorStatus.saved ||
              state.status == NoteEditorStatus.deleted) {
            context.pop();
          } else if (state.status == NoteEditorStatus.notFound) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'This note was deleted'),
              ),
            );
            context.pop();
          } else if (state.status == NoteEditorStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          final isSaving = state.status == NoteEditorStatus.saving;
          return Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Edit note' : 'New note'),
              actions: [
                if (_isEditing) ...[
                  IconButton(
                    icon: const Icon(Icons.auto_awesome),
                    tooltip: 'Study',
                    onPressed: isSaving
                        ? null
                        : () => context.push(
                            '/subjects/${widget.subjectId}/notes/${widget.noteId}/study',
                          ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete',
                    onPressed: isSaving ? null : () => _confirmDelete(context),
                  ),
                ],
                TextButton(
                  onPressed: isSaving ? null : () => _save(context),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
            body: state.status == NoteEditorStatus.loading
                ? const Center(child: CircularProgressIndicator())
                : _EditorForm(
                    formKey: _formKey,
                    titleController: _titleController,
                    contentController: _contentController,
                    onContentChanged: () => setState(() {}),
                  ),
          );
        },
      ),
    );
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<NoteEditorCubit>().save(
      subjectId: widget.subjectId,
      noteId: widget.noteId,
      title: _titleController.text,
      content: _contentController.text,
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final cubit = context.read<NoteEditorCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note'),
        content: const Text('Are you sure you want to delete this note?'),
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
      await cubit.delete(subjectId: widget.subjectId, noteId: widget.noteId!);
    }
  }

  Future<bool> _confirmDiscard(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _EditorForm extends StatelessWidget {
  const _EditorForm({
    required this.formKey,
    required this.titleController,
    required this.contentController,
    required this.onContentChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController contentController;
  final VoidCallback onContentChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: titleController,
              maxLength: CreateNote.maxTitleLength,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final trimmed = (value ?? '').trim();
                if (trimmed.isEmpty ||
                    trimmed.length > CreateNote.maxTitleLength) {
                  return 'Title must be 1 to 80 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextFormField(
                controller: contentController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                maxLength: CreateNote.maxContentLength,
                onChanged: (_) => onContentChanged(),
                decoration: const InputDecoration(
                  labelText: 'Content',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
