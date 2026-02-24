import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumina_book/features/library/models/book.dart';
import 'package:lumina_book/features/library/providers/library_provider.dart';

class MetadataEditForm extends ConsumerStatefulWidget {
  final Book book;
  final VoidCallback onCancel;
  final VoidCallback onSaved;

  const MetadataEditForm({
    super.key,
    required this.book,
    required this.onCancel,
    required this.onSaved,
  });

  @override
  ConsumerState<MetadataEditForm> createState() => _MetadataEditFormState();
}

class _MetadataEditFormState extends ConsumerState<MetadataEditForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _seriesController;
  late TextEditingController _seriesIndexController;
  late TextEditingController _genreController;
  late TextEditingController _summaryController;
  String? _tempCoverPath;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _seriesController = TextEditingController(text: widget.book.series);
    _seriesIndexController = TextEditingController(text: widget.book.seriesIndex?.toString() ?? '');
    _genreController = TextEditingController(text: widget.book.genre);
    _summaryController = TextEditingController(text: widget.book.summary);
    _tempCoverPath = widget.book.coverPath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _seriesController.dispose();
    _seriesIndexController.dispose();
    _genreController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _tempCoverPath = result.files.single.path;
      });
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate()) {
      final updatedBook = widget.book
        ..title = _titleController.text.trim()
        ..author = _authorController.text.trim()
        ..series = _seriesController.text.trim().isEmpty ? null : _seriesController.text.trim()
        ..seriesIndex = int.tryParse(_seriesIndexController.text)
        ..genre = _genreController.text.trim().isEmpty ? null : _genreController.text.trim()
        ..summary = _summaryController.text.trim().isEmpty ? null : _summaryController.text.trim()
        ..coverPath = _tempCoverPath;

      await ref.read(libraryProvider.notifier).updateBook(updatedBook);
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Cover Edit
          Column(
            children: [
              GestureDetector(
                onTap: _pickCover,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 240,
                        height: 360,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 12, offset: const Offset(0, 4)),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _tempCoverPath != null
                            ? Image.file(File(_tempCoverPath!), fit: BoxFit.cover)
                            : Container(color: theme.colorScheme.surfaceContainerHighest),
                      ),
                      Container(
                        width: 240,
                        height: 360,
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 48),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _pickCover,
                icon: const Icon(Icons.image_search_rounded),
                label: const Text('Change Cover'),
              ),
            ],
          ),
          const SizedBox(width: 40),
          // Right: Fields
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Title',
                    hint: 'Book Title',
                    validator: (v) => v == null || v.isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _authorController,
                    label: 'Author',
                    hint: 'Author Name',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildTextField(
                          controller: _seriesController,
                          label: 'Series',
                          hint: 'Series Name',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: _buildTextField(
                          controller: _seriesIndexController,
                          label: 'Index',
                          hint: '#',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _genreController,
                    label: 'Genre',
                    hint: 'e.g. Fantasy, Sci-Fi',
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _summaryController,
                    label: 'Description',
                    hint: 'Book summary...',
                    maxLines: 5,
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: widget.onCancel,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ),
                        child: const Text('Save Changes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: theme.colorScheme.surfaceContainerHighest.withAlpha(100),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}
