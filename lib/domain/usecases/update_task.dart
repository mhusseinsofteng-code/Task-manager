import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpdateTask {
  final TaskRepository repo;
  const UpdateTask(this.repo);

  Future<int> call(Task task) => repo.update(task);
}

