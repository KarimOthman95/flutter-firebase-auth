import 'package:flutter/material.dart';

/// Fixed 8-color palette for subjects (F2 AC2).
const List<int> kSubjectPalette = <int>[
  0xFF6750A4,
  0xFF0061A4,
  0xFF006E1C,
  0xFFB3261E,
  0xFF8E4E00,
  0xFF006874,
  0xFF984061,
  0xFF5D5F5F,
];

/// Bottom sheet for creating or renaming a subject (F2 § 4).
class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({
    super.key,
    required this.title,
    required this.submitLabel,
    this.initialName = '',
    this.initialColorValue,
    this.showColorPicker = true,
  });

  final String title;
  final String submitLabel;
  final String initialName;
  final int? initialColorValue;
  final bool showColorPicker;

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  late final TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();
  late int _selectedColor;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColorValue ?? kSubjectPalette.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Subject name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final trimmed = (value ?? '').trim();
                if (trimmed.isEmpty || trimmed.length > 40) {
                  return 'Enter 1 to 40 characters';
                }
                return null;
              },
            ),
            if (widget.showColorPicker) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: kSubjectPalette
                    .map(
                      (colorValue) => GestureDetector(
                        onTap: () =>
                            setState(() => _selectedColor = colorValue),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(colorValue),
                          child: _selectedColor == colorValue
                              ? const Icon(Icons.check, color: Colors.white)
                              : null,
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!_formKey.currentState!.validate()) return;
                Navigator.of(context).pop((
                  name: _controller.text.trim(),
                  colorValue: _selectedColor,
                ));
              },
              child: Text(widget.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
