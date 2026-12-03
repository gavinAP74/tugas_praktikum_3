import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:tugas_praktikum_3/main.dart';
import 'package:tugas_praktikum_3/models/task.dart';
import 'package:tugas_praktikum_3/providers/task_provider.dart';
import 'package:tugas_praktikum_3/screens/task_list_page.dart';

void main() {
  group('TaskProvider', () {
    test('addTask menambah tugas dan mengabaikan judul kosong', () {
      final provider = TaskProvider();
      provider.addTask('  Belajar Provider  ');
      provider.addTask('   ');

      expect(provider.totalCount, 1);
      expect(provider.tasks.single.title, 'Belajar Provider');
      expect(provider.tasks.single.isDone, isFalse);
    });

    test('toggleTask membalik status dan memperbarui hitungan', () {
      final provider = TaskProvider();
      final task = provider.addTask('Belajar Provider')!;
      expect(provider.completedCount, 0);
      expect(provider.activeCount, 1);

      provider.toggleTask(task.id);
      expect(provider.tasks.single.isDone, isTrue);
      expect(provider.completedCount, 1);
      expect(provider.activeCount, 0);

      provider.toggleTask(task.id);
      expect(provider.tasks.single.isDone, isFalse);
      expect(provider.completedCount, 0);
    });

    test('deleteTask menghapus tugas berdasarkan id', () {
      final provider = TaskProvider();
      final keep = provider.addTask('Tugas A')!;
      final remove = provider.addTask('Tugas B')!;

      provider.deleteTask(remove.id);
      expect(provider.tasks.map((t) => t.id), [keep.id]);

      provider.deleteTask('id-tidak-ada');
      expect(provider.totalCount, 1);
    });

    test('notifyListeners dipanggil untuk setiap mutasi valid', () {
      final provider = TaskProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      final task = provider.addTask('Tugas')!;
      provider.toggleTask(task.id);
      provider.deleteTask('id-tidak-ada');
      provider.deleteTask(task.id);

      expect(notifications, 3);
    });
  });

  group('TaskListPage', () {
    Widget buildApp(TaskProvider provider) {
      return ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: TaskListPage()),
      );
    }

    testWidgets('UI reaktif: tambah, centang, dan hapus tanpa setState',
        (tester) async {
      final provider = TaskProvider(
        initialTasks: const [Task(id: 'seed-1', title: 'Tugas Awal')],
      );
      await tester.pumpWidget(buildApp(provider));

      expect(find.text('Tugas Awal'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2)); // Total & Belum
      expect(find.text('0'), findsOneWidget); // Selesai

      // Tambah tugas lewat form (setState hanya untuk controller/error lokal).
      await tester.enterText(find.byType(TextField), 'Tugas Baru');
      await tester.tap(find.widgetWithText(FilledButton, 'Tambah'));
      await tester.pump();

      expect(find.text('Tugas Baru'), findsOneWidget);
      expect(provider.totalCount, 2);
      expect(find.text('2'), findsNWidgets(2));

      // Centang tugas pertama.
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();

      expect(provider.tasks.first.isDone, isTrue);
      expect(find.text('2'), findsOneWidget); // Total
      expect(find.text('1'), findsNWidgets(2)); // Selesai & Belum

      // Hapus tugas 'Tugas Baru'.
      final deleteButton = find.descendant(
        of: find.widgetWithText(ListTile, 'Tugas Baru'),
        matching: find.byIcon(Icons.delete_outline),
      );
      await tester.tap(deleteButton);
      await tester.pump();

      expect(find.text('Tugas Baru'), findsNothing);
      expect(provider.totalCount, 1);
    });

    testWidgets('menampilkan pesan kosong saat belum ada tugas',
        (tester) async {
      await tester.pumpWidget(buildApp(TaskProvider()));

      expect(
        find.text('Belum ada tugas. Tambahkan tugas pertamamu.'),
        findsOneWidget,
      );
    });

    testWidgets('MyApp menyediakan ChangeNotifierProvider', (tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(TaskListPage), findsOneWidget);
      expect(tester.element(find.byType(TaskListPage)).read<TaskProvider>(),
          isA<TaskProvider>());
    });
  });
}
