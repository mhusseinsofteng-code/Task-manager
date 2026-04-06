import '../models/task_model.dart';
import 'database_helper.dart';

class TaskLocalDataSource {
  final DatabaseHelper db;
  const TaskLocalDataSource(this.db);

  Future<List<TaskModel>> getAll() async {
    final rows = await db.queryAll(DatabaseHelper.tasksTable);
    return rows.map(TaskModel.fromMap).toList();
  }

  Future<int> create(TaskModel model) async {
    return db.insert(DatabaseHelper.tasksTable, model.toMap());
  }

  Future<int> update(TaskModel model) async {
    final id = model.id;
    if (id == null) {
      throw StateError('Cannot update a task without an id');
    }
    return db.updateById(
      DatabaseHelper.tasksTable,
      model.toMap(),
      id: id,
    );
  }

  Future<int> delete(int id) async {
    return db.deleteById(DatabaseHelper.tasksTable, id: id);
  }
}

