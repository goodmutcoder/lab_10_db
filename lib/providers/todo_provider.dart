import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/todo.dart';

class TodoProvider extends ChangeNotifier {
  static const _kTodosKey = 'todos_json';
  static const _kDarkModeKey = 'dark_mode';

  final List<Todo> _todos = [];
  String _query = '';
  ThemeMode _themeMode = ThemeMode.system;

  List<Todo> get todos {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(_todos);

    return _todos
        .where((t) =>
            t.title.toLowerCase().contains(q) ||
            t.notes.toLowerCase().contains(q))
        .toList(growable: false);
  }

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    // theme
    final darkMode = prefs.getBool(_kDarkModeKey);
    if (darkMode != null) _themeMode = darkMode ? ThemeMode.dark : ThemeMode.light;

    // todos
    final raw = prefs.getString(_kTodosKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _todos
          ..clear()
          ..addAll(decoded.map((e) => Todo.fromJson(Map<String, dynamic>.from(e))));
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_todos.map((t) => t.toJson()).toList());
    await prefs.setString(_kTodosKey, raw);
  }

  void setSearchQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkModeKey, enabled);
  }

  Future<void> addTodo(Todo todo) async {
    _todos.insert(0, todo);
    notifyListeners();
    await _save();
  }

  Future<void> updateTodo(Todo updated) async {
    final idx = _todos.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;

    _todos[idx] = updated;
    notifyListeners();
    await _save();
  }

  Future<void> toggleDone(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx == -1) return;

    _todos[idx] = _todos[idx].copyWith(done: !_todos[idx].done);
    notifyListeners();
    await _save();
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = _todos.removeAt(oldIndex);
    _todos.insert(newIndex, item);
    notifyListeners();
    await _save();
  }
}