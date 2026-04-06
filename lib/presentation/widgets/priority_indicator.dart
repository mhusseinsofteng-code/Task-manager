import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';

class PriorityIndicator extends StatelessWidget {
  final TaskPriority priority;
  final double size;
  const PriorityIndicator({
    super.key,
    required this.priority,
    this.size = 10,
  });

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor(priority);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size),
      ),
    );
  }

  static Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return const Color(0xFFEF4444); // red
      case TaskPriority.medium:
        return const Color(0xFFF59E0B); // yellow/amber
      case TaskPriority.low:
        return const Color(0xFF22C55E); // green
    }
  }
}

