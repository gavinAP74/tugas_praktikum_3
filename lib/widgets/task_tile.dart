import 'package:flutter/material.dart';

import '../models/task.dart';

/// Form tambah tugas. Mengelola controller teks secara lokal karena itu
/// state milik widget, bukan data aplikasi.
class TaskForm extends StatefulWidget {
  const TaskForm({super.key, required this.onSubmit});

  /// Callback dipanggil dengan judul yang sudah di-trim. Mengembalikan `false`
  /// bila judul ditolak provider.
  final bool Function(String title) onSubmit;

  @override
  State<TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<TaskForm> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final accepted = widget.onSubmit(_controller.text);
    if (!accepted) {
      setState(() => _errorText = 'Judul tugas tidak boleh kosong');
      return;
    }
    setState(() => _errorText = null);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Tugas baru',
                hintText: 'Contoh: Menyelesaikan laporan praktikum',
                errorText: _errorText,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris tugas: checkbox, judul, dan tombol hapus.
class TaskTile extends StatelessWidget {
  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Checkbox(
        value: task.isDone,
        onChanged: (_) => onToggle(),
      ),
      title: Text(
        task.title,
        style: task.isDone
            ? theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : theme.textTheme.bodyLarge,
      ),
      trailing: IconButton(
        tooltip: 'Hapus tugas',
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
      onTap: onToggle,
    );
  }
}
