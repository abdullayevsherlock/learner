import 'package:flutter/material.dart';

import '../data/paste.dart';
import '../look.dart';
import '../widgets/pieces.dart';

/// The sheet to write a note. [onSave] saves the text and answers with a short message, which is
/// given back; closing the sheet gives null, and [text] still has what was written.
Future<String?> writeNote(
  BuildContext context, {
  required String title,
  required TextEditingController text,
  required String save,
  required String Function(String) onSave,
  VoidCallback? onDelete,
}) => showSheet<String>(context, (_) => _NoteSheet(title: title, text: text, save: save, onSave: onSave, onDelete: onDelete));

/// A panel that comes up from the bottom, above the keyboard.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(12, 12, 12, 16 + MediaQuery.viewInsetsOf(context).bottom + MediaQuery.viewPaddingOf(context).bottom),
    child: Panel(child: builder(context)),
  ),
);

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.title, required this.text, required this.save, required this.onSave, this.onDelete});
  final String title, save;
  final TextEditingController text;
  final String Function(String) onSave;
  final VoidCallback? onDelete;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  String? _wrong;

  void _save() {
    if (widget.text.text.trim().isEmpty) return setState(() => _wrong = 'Write something first.');
    try {
      Navigator.pop(context, widget.onSave(widget.text.text));
    } on BadCards catch (e) {
      setState(() => _wrong = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), style = Letters.body.copyWith(fontSize: 17, height: 1.45, fontFamily: Letters.rounded, color: look.cardInk);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: Letters.heading),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(color: look.card2, borderRadius: BorderRadius.circular(Corner.box)),
            child: TextField(
              controller: widget.text,
              autofocus: true,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              style: style,
              onChanged: (_) => _wrong == null ? null : setState(() => _wrong = null),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                hintText: 'A word, a thought or a link. Rough is fine.',
                hintMaxLines: 3,
                hintStyle: style.copyWith(color: look.cardInk2),
              ),
            ),
          ),
          if (_wrong != null) ...[
            const SizedBox(height: 10),
            Text(_wrong!, style: Letters.small.copyWith(fontWeight: FontWeight.w700, color: look.bad)),
          ],
          const SizedBox(height: 16),
          BigKey(widget.save, onTap: _save),
          if (widget.onDelete != null) ...[
            const SizedBox(height: 14),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onDelete!();
              },
              child: Text('Delete the note', style: Letters.name.copyWith(fontFamily: Letters.rounded, color: look.bad)),
            ),
          ],
        ],
      ),
    );
  }
}
