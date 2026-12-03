import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas Mahasiswa'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const TaskSummary(),
          TaskForm(
            onSubmit: (title) => provider.addTask(title) != null,
          ),
          const Divider(height: 1),
          const Expanded(child: TaskList()),
        ],
      ),
    );
  }
}

/// Ringkasan jumlah tugas. Memakai [Selector] agar hanya dibangun ulang saat
/// angka berubah, bukan setiap kali daftar tugas berubah.
class TaskSummary extends StatelessWidget {
  const TaskSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<TaskProvider, ({int total, int done, int active})>(
      selector: (_, provider) => (
        total: provider.totalCount,
        done: provider.completedCount,
        active: provider.activeCount,
      ),
      builder: (context, summary, _) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _SummaryItem(
                label: 'Total',
                value: summary.total,
                icon: Icons.list_alt,
              ),
              _SummaryItem(
                label: 'Selesai',
                value: summary.done,
                icon: Icons.check_circle_outline,
              ),
              _SummaryItem(
                label: 'Belum',
                value: summary.active,
                icon: Icons.radio_button_unchecked,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

/// Daftar tugas. [Consumer] membangun ulang daftar setiap kali
/// [TaskProvider] memanggil `notifyListeners()`.
class TaskList extends StatelessWidget {
  const TaskList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, provider, _) {
        final tasks = provider.tasks;

        if (tasks.isEmpty) {
          return const Center(
            child: Text('Belum ada tugas. Tambahkan tugas pertamamu.'),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: tasks.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final Task task = tasks[index];
            return TaskTile(
              key: ValueKey(task.id),
              task: task,
              onToggle: () => provider.toggleTask(task.id),
              onDelete: () => provider.deleteTask(task.id),
            );
          },
        );
      },
    );
  }
}
