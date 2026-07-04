import 'package:flutter/material.dart';

import '../models/note.dart';
import '../services/firestore_service.dart';

/// Screen used for both creating a new note and editing an existing one.
///
/// Pass [note] to enable edit mode — the fields will be pre-populated.
/// Leave [note] as null (default) for add mode.
class AddEditNoteScreen extends StatefulWidget {
  const AddEditNoteScreen({super.key, this.note});

  /// The note to edit. If null, the screen operates in "Add" mode.
  final Note? note;

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  // ── Form state ────────────────────────────────────────────────────────────

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  /// Whether the Save operation is in progress.
  bool _isSaving = false;

  /// True when the screen is in edit mode.
  bool get _isEditMode => widget.note != null;

  final FirestoreService _service = FirestoreService();

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Pre-populate controllers with existing note data (edit mode) or empty.
    _titleController =
        TextEditingController(text: widget.note?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.note?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ── Save logic ────────────────────────────────────────────────────────────

  Future<void> _save() async {
    // Validate all form fields first.
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);

    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();

    try {
      if (_isEditMode) {
        // Update existing note.
        await _service.updateNote(
          id: widget.note!.id,
          title: title,
          description: description,
        );
      } else {
        // Create a new note.
        await _service.addNote(title: title, description: description);
      }

      if (!mounted) return;

      // Show success feedback on the calling screen's scaffold.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Note updated successfully!'
                : 'Note added successfully!',
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      // Show inline error message without leaving the screen.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,

      // ── AppBar ────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Text(_isEditMode ? 'Edit Note' : 'Add Note'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          tooltip: 'Back',
        ),
      ),

      // ── Form body ─────────────────────────────────────────────────────────
      body: GestureDetector(
        // Dismiss keyboard when tapping outside input fields.
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Section header ───────────────────────────────────────
                Text(
                  _isEditMode
                      ? 'Update your note details below.'
                      : 'Fill in the details for your new note.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 28),

                // ── Title field ───────────────────────────────────────────
                TextFormField(
                  controller: _titleController,
                  enabled: !_isSaving,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter a short, descriptive title',
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title cannot be empty.';
                    }
                    if (value.trim().length < 2) {
                      return 'Title must be at least 2 characters.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // ── Description field ─────────────────────────────────────
                TextFormField(
                  controller: _descriptionController,
                  enabled: !_isSaving,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 7,
                  minLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Write your note content here…',
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(bottom: 80),
                      child: Icon(Icons.description_outlined),
                    ),
                    alignLabelWithHint: true,
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Description cannot be empty.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ── Save button ───────────────────────────────────────────
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      disabledBackgroundColor:
                          colors.primary.withValues(alpha: 0.6),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditMode ? 'Update Note' : 'Save Note',
                          ),
                  ),
                ),

                const SizedBox(height: 16),

                // ── Cancel button (secondary) ─────────────────────────────
                OutlinedButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
