import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.priority,
    required super.dueDate,
    required super.isCompleted,
  });

  factory TaskModel.fromMap(Map<String, Object?> map) {
    return TaskModel(
      id: map['id'] as int?,
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      category: _categoryFromString((map['category'] as String?) ?? 'Personal'),
      priority: _priorityFromString((map['priority'] as String?) ?? 'Low'),
      dueDate: DateTime.fromMillisecondsSinceEpoch((map['dueDate'] as int?) ?? 0),
      isCompleted: ((map['isCompleted'] as int?) ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'category': categoryLabel(category),
      'priority': priorityLabel(priority),
      'dueDate': dueDate.millisecondsSinceEpoch,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  static String categoryLabel(TaskCategory c) {
    switch (c) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.study:
        return 'Study';
      case TaskCategory.personal:
        return 'Personal';
    }
  }

  static TaskCategory _categoryFromString(String s) {
    switch (s) {
      case 'Work':
        return TaskCategory.work;
      case 'Study':
        return TaskCategory.study;
      case 'Personal':
      default:
        return TaskCategory.personal;
    }
  }

  static String priorityLabel(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }

  static TaskPriority _priorityFromString(String s) {
    switch (s) {
      case 'High':
        return TaskPriority.high;
      case 'Medium':
        return TaskPriority.medium;
      case 'Low':
      default:
        return TaskPriority.low;
    }
  }
}

