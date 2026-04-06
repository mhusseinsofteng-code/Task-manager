import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.tasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              leading: const Icon(Icons.search),
              hintText: 'Search by title',
              onChanged: provider.setQuery,
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: provider.load,
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : tasks.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      Center(
                        child: Text(
                          'No tasks yet.\nTap + to add one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      final taskProvider = context.read<TaskProvider>();

                      return Dismissible(
                        key: ValueKey('task_${task.id}_${task.title}'),
                        background: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 18),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete task?'),
                                  content: Text('Delete "${task.title}"?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(context, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              ) ??
                              false;
                        },
                        onDismissed: (_) async {
                          final id = task.id;
                          if (id != null) {
                            await taskProvider.remove(id);
                          }
                        },
                        child: TaskCard(
                          task: task,
                          onToggleCompleted: (v) =>
                              taskProvider.toggleCompleted(task, v),
                          onTap: () async {
                            final updated = await Navigator.push<Task?>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TaskFormScreen(existing: task),
                              ),
                            );
                            if (!context.mounted) return;
                            if (updated != null) {
                              await taskProvider.edit(updated);
                            }
                          },
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final taskProvider = context.read<TaskProvider>();
          final created = await Navigator.push<Task?>(
            context,
            MaterialPageRoute(builder: (_) => const TaskFormScreen()),
          );
          if (!context.mounted) return;
          if (created != null) {
            await taskProvider.add(created);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

