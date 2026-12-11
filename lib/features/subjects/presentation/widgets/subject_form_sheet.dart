import 'package:flutter/material.dart';

import '../../domain/constants/subject_palette.dart';
import '../../domain/validators/subject_validators.dart';

/// Result returned from [SubjectFormSheet].
class SubjectFormResult {
  const SubjectFormResult({required this.name, required this.colorValue});

  final String name;
  final int colorValue;
}

/// Modal bottom sheet for creating or renaming a subject.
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
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _selectedColor;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColorValue ?? SubjectPalette.colors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      SubjectFormResult(name: _nameController.text, colorValue: _selectedColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: SubjectValidators.maxNameLength,
                validator: SubjectValidators.validateName,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(labelText: 'Subject name'),
              ),
              if (widget.showColorPicker) ...[
                const SizedBox(height: 12),
                Text('Color', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final colorValue in SubjectPalette.colors)
                      _ColorChoiceDot(
                        colorValue: colorValue,
                        selected: _selectedColor == colorValue,
                        onTap: () =>
                            setState(() => _selectedColor = colorValue),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: Text(widget.submitLabel)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorChoiceDot extends StatelessWidget {
  const _ColorChoiceDot({
    required this.colorValue,
    required this.selected,
    required this.onTap,
  });

  final int colorValue;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Color(colorValue),
          shape: BoxShape.circle,
          border: selected ? Border.all(color: Colors.black87, width: 3) : null,
        ),
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : null,
      ),
    );
  }
}
