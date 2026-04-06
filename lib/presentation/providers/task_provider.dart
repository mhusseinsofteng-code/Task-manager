import 'package:flutter/foundation.dart';

import '../../data/local/database_helper.dart';
import '../../data/local/task_local_data_source.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/update_task.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider() : _repo = TaskRepositoryImpl(
          TaskLocalDataSource(DatabaseHelper.instance),
        ) {
    _getTasks = GetTasks(_repo);
    _createTask = CreateTask(_repo);
    _updateTask = UpdateTask(_repo);
    _deleteTask = DeleteTask(_repo);
  }

  final TaskRepositoryImpl _repo;
  late final GetTasks _getTasks;
  late final CreateTask _createTask;
  late final UpdateTask _updateTask;
  late final DeleteTask _deleteTask;

  bool _loading = false;
  String _query = '';
  List<Task> _tasks = const [];

  bool get loading => _loading;
  String get query => _query;

  List<Task> get tasks {
    final filtered = _query.trim().isEmpty
        ? _tasks
        : _tasks
            .where(
              (t) => t.title.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList(growable: false);
    return _sorted(filtered);
  }

  Future<void> load() async {
    _setLoading(true);
    try {
      _tasks = await _getTasks();
    } finally {
      _setLoading(false);
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> add(Task task) async {
    await _createTask(task);
    await load();
  }

  Future<void> edit(Task task) async {
    await _updateTask(task);
    await load();
  }

  Future<void> remove(int id) async {
    await _deleteTask(id);
    await load();
  }

  Future<void> toggleCompleted(Task task, bool isCompleted) async {
    await _repo.update(task.copyWith(isCompleted: isCompleted));
    await load();
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  List<Task> _sorted(List<Task> input) {
    final list = input.toList(growable: false);
    final now = DateTime.now();
    int priorityWeight(TaskPriority p) {
      switch (p) {
        case TaskPriority.high:
          return 0;
        case TaskPriority.medium:
          return 1;
        case TaskPriority.low:
          return 2;
      }
    }

    int isOverdue(Task t) {
      final due = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day);
      final today = DateTime(now.year, now.month, now.day);
      return due.isBefore(today) ? 0 : 1; // overdue first
    }

    list.sort((a, b) {
      // incomplete first
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      // overdue first among incomplete
      final overdueCmp = isOverdue(a).compareTo(isOverdue(b));
      if (overdueCmp != 0) return overdueCmp;
      // higher priority first
      final pCmp = priorityWeight(a.priority).compareTo(priorityWeight(b.priority));
      if (pCmp != 0) return pCmp;
      // upcoming (earlier due date) first
      final dCmp = a.dueDate.compareTo(b.dueDate);
      if (dCmp != 0) return dCmp;
      // stable tie-break
      return (a.id ?? 0).compareTo(b.id ?? 0);
    });
    return list;
  }
}

