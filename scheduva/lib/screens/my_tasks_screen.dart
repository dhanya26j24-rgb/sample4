import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../models/task_item.dart';
import '../providers/task_provider.dart';

class MyTasksScreen extends StatelessWidget {
  const MyTasksScreen({super.key});

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return AppColors.success;
      case TaskPriority.medium:
        return AppColors.warning;
      case TaskPriority.high:
        return AppColors.error;
    }
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
    }
  }

  void _showTaskSheet(BuildContext context, {TaskItem? existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController =
        TextEditingController(text: existing?.description ?? '');
    DateTime dueDate =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 3));
    TaskPriority priority = existing?.priority ?? TaskPriority.medium;
    TaskStatus status = existing?.status ?? TaskStatus.pending;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 8,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null ? 'Add Task' : 'Edit Task',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                            color: AppColors.navyBlue,
                          ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      autofocus: existing == null,
                      decoration: const InputDecoration(labelText: 'Task Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dueDate,
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2032),
                        );
                        if (picked != null) {
                          setState(() => dueDate = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        'Due: ${DateFormat('dd MMM yyyy').format(dueDate)}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<TaskPriority>(
                            value: priority,
                            decoration:
                                const InputDecoration(labelText: 'Priority'),
                            items: TaskPriority.values
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(_priorityLabel(p)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => priority = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<TaskStatus>(
                            value: status,
                            decoration:
                                const InputDecoration(labelText: 'Status'),
                            items: TaskStatus.values
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(_statusLabel(s)),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => status = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        final name = nameController.text.trim();
                        if (name.isEmpty) return;

                        final provider = context.read<TaskProvider>();
                        if (existing == null) {
                          provider.addTask(
                            name: name,
                            description: descController.text,
                            dueDate: dueDate,
                            priority: priority,
                            status: status,
                          );
                        } else {
                          provider.updateTask(
                            id: existing.id,
                            name: name,
                            description: descController.text,
                            dueDate: dueDate,
                            priority: priority,
                            status: status,
                          );
                        }
                        Navigator.of(ctx).pop();
                      },
                      child: Text(existing == null ? 'Save Task' : 'Update'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.tasks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.task_alt_outlined,
                      size: 56,
                      color: AppColors.mutedText,
                    ),
                    const SizedBox(height: 12),
                    Text('No tasks yet.', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Tap + to add your first task.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          final upcoming = provider.upcomingDeadlines;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: [
              // Task Completion Tracking Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Completion Progress',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.navyBlue,
                            ),
                          ),
                          Text(
                            '${provider.completionPercentage}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.lightBlue,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: provider.completionRate,
                          minHeight: 8,
                          backgroundColor: AppColors.skyBlue,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.navyBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _StatPill(
                            label: 'Pending',
                            count: provider.pendingCount,
                            color: AppColors.lightBlue,
                          ),
                          const SizedBox(width: 8),
                          _StatPill(
                            label: 'Completed',
                            count: provider.completedCount,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 8),
                          _StatPill(
                            label: 'Overdue',
                            count: provider.overdueCount,
                            color: AppColors.error,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Upcoming Deadlines',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: AppColors.navyBlue,
                  ),
                ),
                const SizedBox(height: 8),
                ...upcoming.map(
                  (t) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Card(
                      color: AppColors.skyBlue,
                      child: ListTile(
                        dense: true,
                        leading: const Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: AppColors.navyBlue,
                        ),
                        title: Text(
                          t.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.navyBlue,
                          ),
                        ),
                        trailing: Text(
                          DateFormat('dd MMM').format(t.dueDate),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.lightBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                'All Tasks',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: AppColors.navyBlue,
                ),
              ),
              const SizedBox(height: 8),
              ...provider.tasks.map((task) {
                final isDone = task.status == TaskStatus.completed;
                final overdue = provider.isOverdue(task);
                final pColor = _priorityColor(task.priority);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    leading: Checkbox(
                      value: isDone,
                      onChanged: (_) => provider.toggleCompleted(task.id),
                    ),
                    title: Text(
                      task.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color:
                            isDone ? AppColors.mutedText : AppColors.navyBlue,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (task.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            task.description,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          'Due: ${DateFormat('dd MMM yyyy').format(task.dueDate)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: overdue
                                ? AppColors.error
                                : AppColors.lightBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          children: [
                            _Badge(
                              label: _priorityLabel(task.priority),
                              color: pColor,
                            ),
                            _Badge(
                              label: overdue
                                  ? 'Overdue'
                                  : _statusLabel(task.status),
                              color: overdue
                                  ? AppColors.error
                                  : isDone
                                      ? AppColors.success
                                      : AppColors.navyBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () =>
                              _showTaskSheet(context, existing: task),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 20,
                            color: AppColors.error,
                          ),
                          onPressed: () => provider.deleteTask(task.id),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
