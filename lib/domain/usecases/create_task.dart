import '../entities/task.dart';
import '../repositories/task_repository.dart';

class CreateTask {
  final TaskRepository repo;
  const CreateTask(this.repo);

  Future<int> call(Task task) => repo.create(task);
}

