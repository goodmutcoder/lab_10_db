import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/todo.dart';
import '../providers/todo_provider.dart';
import '../widgets/todo_tile.dart';
import 'add_edit_todo_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _openSettings(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _addTodo(BuildContext context) async {
    final Todo? created = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditTodoScreen()),
    );

    if (created != null && context.mounted) {
      await context.read<TodoProvider>().addTodo(created);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todo added')),
      );
    }
  }

  Future<void> _editTodo(BuildContext context, Todo todo) async {
    final Todo? updated = await Navigator.push<Todo>(
      context,
      MaterialPageRoute(builder: (_) => AddEditTodoScreen(editTodo: todo)),
    );

    if (updated != null && context.mounted) {
      await context.read<TodoProvider>().updateTodo(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todo updated')),
      );
    }
  }

  Future<bool> _confirmDelete(BuildContext context, Todo todo) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete?'),
        content: Text('Delete "${todo.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Todo _makeQuickTodo() {
    final id = const Uuid().v4();
    return Todo(
      id: id,
      title: 'New Todo',
      notes: '',
      done: false,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TodoProvider>();
    final todos = provider.todos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FlutterDB Todo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _openSettings(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTodo(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: provider.setSearchQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search todos...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: todos.isEmpty
                ? Center(
                    child: FilledButton.tonal(
                      onPressed: () async {
                        // quick add for testing
                        await provider.addTodo(_makeQuickTodo());
                      },
                      child: const Text('No todos yet — tap to create one'),
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                    itemCount: todos.length,
                    onReorder: (oldIndex, newIndex) => provider.reorder(oldIndex, newIndex),
                    itemBuilder: (context, index) {
                      final todo = todos[index];

                      return Dismissible(
                        key: ValueKey(todo.id),
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          color: Colors.blue,
                          child: const Icon(Icons.edit, color: Colors.white),
                        ),
                        secondaryBackground: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (direction) async {
                          if (direction == DismissDirection.startToEnd) {
                            await _editTodo(context, todo);
                            return false;
                          } else {
                            return _confirmDelete(context, todo);
                          }
                        },
                        onDismissed: (_) async {
                          await provider.deleteTodo(todo.id);
                        },
                        child: TodoTile(
                          key: ValueKey('tile-${todo.id}'),
                          todo: todo,
                          reorderIndex: index,
                          onTap: () => _editTodo(context, todo),
                          onToggle: () => provider.toggleDone(todo.id),
                          onDelete: () async {
                            final ok = await _confirmDelete(context, todo);
                            if (ok) await provider.deleteTodo(todo.id);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}