import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/task.dart';
import '../widgets/priority_indicator.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? existing;
  const TaskFormScreen({super.key, this.existing});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  TaskCategory _category = TaskCategory.personal;
  TaskPriority _priority = TaskPriority.low;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    if (t != null) {
      _titleController.text = t.title;
      _descController.text = t.description;
      _category = t.category;
      _priority = t.priority;
      _dueDate = t.dueDate;
      _isCompleted = t.isCompleted;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String get _formattedDueDate => DateFormat.yMMMEd().format(_dueDate);

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() => _dueDate = DateTime(picked.year, picked.month, picked.day, 12));
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final existing = widget.existing;
    final task = Task(
      id: existing?.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      dueDate: _dueDate,
      isCompleted: _isCompleted,
    );
    Navigator.pop(context, task);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'Add Task'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g., Finish project report',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title is required';
                if (v.trim().length < 3) return 'Title is too short';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descController,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Add details (optional)',
              ),
              validator: (v) {
                if (v == null) return null;
                if (v.trim().length > 500) return 'Description is too long';
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<TaskCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: const [
                      DropdownMenuItem(
                        value: TaskCategory.work,
                        child: Text('Work'),
                      ),
                      DropdownMenuItem(
                        value: TaskCategory.study,
                        child: Text('Study'),
                      ),
                      DropdownMenuItem(
                        value: TaskCategory.personal,
                        child: Text('Personal'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _category = v ?? _category),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<TaskPriority>(
                    initialValue: _priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const [
                      DropdownMenuItem(
                        value: TaskPriority.high,
                        child: Row(
                          children: [
                            PriorityIndicator(priority: TaskPriority.high),
                            SizedBox(width: 8),
                            Text('High'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: TaskPriority.medium,
                        child: Row(
                          children: [
                            PriorityIndicator(priority: TaskPriority.medium),
                            SizedBox(width: 8),
                            Text('Medium'),
                          ],
                        ),
                      ),
                      DropdownMenuItem(
                        value: TaskPriority.low,
                        child: Row(
                          children: [
                            PriorityIndicator(priority: TaskPriority.low),
                            SizedBox(width: 8),
                            Text('Low'),
                          ],
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _priority = v ?? _priority),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _pickDueDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Due date',
                  suffixIcon: Icon(Icons.calendar_month),
                ),
                child: Text(_formattedDueDate),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              value: _isCompleted,
              onChanged: (v) => setState(() => _isCompleted = v),
              title: const Text('Completed'),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(isEdit ? 'Save changes' : 'Create task'),
            ),
          ],
        ),
      ),
    );
  }
}

