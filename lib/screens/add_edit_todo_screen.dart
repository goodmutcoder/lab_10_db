import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/todo.dart';

class AddEditTodoScreen extends StatefulWidget {
  final Todo? editTodo;

  const AddEditTodoScreen({super.key, this.editTodo});

  @override
  State<AddEditTodoScreen> createState() => _AddEditTodoScreenState();
}

class _AddEditTodoScreenState extends State<AddEditTodoScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.editTodo?.title ?? '');
    _notes = TextEditingController(text: widget.editTodo?.notes ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final isEdit = widget.editTodo != null;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    final todo = Todo(
      id: isEdit ? widget.editTodo!.id : const Uuid().v4(),
      title: _title.text.trim(),
      notes: _notes.text.trim(),
      done: isEdit ? widget.editTodo!.done : false,
      createdAtMs: isEdit ? widget.editTodo!.createdAtMs : nowMs,
    );

    Navigator.pop(context, todo);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editTodo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Todo' : 'Add Todo'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Title is required';
                if (value.length < 3) return 'Title must be at least 3 characters';
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isNotEmpty && value.length < 5) {
                  return 'Notes must be 5+ characters or leave blank';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Update' : 'Add'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}