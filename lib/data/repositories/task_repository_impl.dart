import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../local/task_local_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource local;
  const TaskRepositoryImpl(this.local);

  @override
  Future<int> create(Task task) {
    final model = TaskModel(
      title: task.title,
      description: task.description,
      category: task.category,
      priority: task.priority,
      dueDate: task.dueDate,
      isCompleted: task.isCompleted,
    );
    return local.create(model);
  }

  @override
  Future<int> delete(int id) => local.delete(id);

  @override
  Future<List<Task>> getAll() => local.getAll();

  @override
  Future<int> update(Task task) {
    final model = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category,
      priority: task.priority,
      dueDate: task.dueDate,
      isCompleted: task.isCompleted,
    );
    return local.update(model);
  }
}

