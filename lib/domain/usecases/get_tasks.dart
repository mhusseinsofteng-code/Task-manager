import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTasks {
  final TaskRepository repo;
  const GetTasks(this.repo);

  Future<List<Task>> call() => repo.getAll();
}

