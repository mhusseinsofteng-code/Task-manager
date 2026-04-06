import '../repositories/task_repository.dart';

class DeleteTask {
  final TaskRepository repo;
  const DeleteTask(this.repo);

  Future<int> call(int id) => repo.delete(id);
}

