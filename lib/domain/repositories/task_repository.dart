import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getAll();
  Future<int> create(Task task);
  Future<int> update(Task task);
  Future<int> delete(int id);
}

