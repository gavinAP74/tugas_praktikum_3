import 'package:flutter/foundation.dart';

import '../models/task.dart';

/// Business logic state daftar tugas.
///
/// Tidak ada dependensi ke widget di file ini: seluruh manipulasi data terjadi
/// di sini dan UI hanya membaca lewat [Consumer]/[Selector]. Data masih
/// in-memory, belum persisten ke database.
class TaskProvider extends ChangeNotifier {
  TaskProvider({List<Task>? initialTasks})
      : _tasks = List<Task>.unmodifiable(initialTasks ?? const <Task>[]);

  List<Task> _tasks;
  int _nextId = 0;

  /// Daftar tugas read-only untuk dikonsumsi UI.
  ///
  /// [List.unmodifiable] diperlukan karena [Selector] membandingkan list dengan
  /// `==`; list yang sama mutasi in-place akan selalu dianggap tidak berubah.
  List<Task> get tasks => _tasks;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isDone).length;
  int get activeCount => totalCount - completedCount;

  /// Menambah tugas baru. Mengembalikan `null` bila judul kosong.
  Task? addTask(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return null;

    final task = Task(id: _generateId(), title: trimmed);
    _tasks = List<Task>.unmodifiable([..._tasks, task]);
    notifyListeners();
    return task;
  }

  /// Membalik status selesai/belum selesai. No-op bila id tidak ditemukan.
  void toggleTask(String id) {
    var found = false;
    final updated = _tasks.map((task) {
      if (task.id != id) return task;
      found = true;
      return task.copyWith(isDone: !task.isDone);
    }).toList(growable: false);

    if (!found) return;
    _tasks = List<Task>.unmodifiable(updated);
    notifyListeners();
  }

  /// Menghapus tugas berdasarkan id. No-op bila id tidak ditemukan.
  void deleteTask(String id) {
    final updated = _tasks.where((task) => task.id != id).toList(growable: false);
    if (updated.length == _tasks.length) return;
    _tasks = List<Task>.unmodifiable(updated);
    notifyListeners();
  }

  String _generateId() {
    // Ponytail: counter lokal cukup untuk data in-memory. Ganti dengan
    // timestamp/UUID saat data mulai dipersistenkan.
    String id;
    do {
      id = 'task-${_nextId++}';
    } while (_tasks.any((t) => t.id == id));
    return id;
  }
}
