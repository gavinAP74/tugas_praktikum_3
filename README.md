# Tugas Praktikum 3 — State Management dengan Provider

Aplikasi **Daftar Tugas Mahasiswa** berbasis Flutter yang menerapkan state management menggunakan package `provider`. Seluruh business logic state dipisahkan dari UI, dan tampilan diperbarui otomatis setiap kali state berubah tanpa `setState` untuk data provider.

Data disimpan **in-memory** (belum persisten ke database) — data hilang saat aplikasi ditutup.

## Fitur

- Menampilkan daftar tugas.
- Menambah tugas baru lewat form (judul kosong ditolak).
- Menandai tugas selesai / belum selesai (checkbox atau tap baris).
- Menghapus tugas.
- Ringkasan jumlah tugas: Total, Selesai, dan Belum.

## Tujuan Praktikum

1. Menerapkan state management menggunakan Provider pada aplikasi Flutter.
2. Memisahkan business logic state dari UI.
3. Membuat UI reaktif yang diperbarui otomatis saat state berubah.

## Konsep yang Diterapkan

| Teknik | Lokasi | Kegunaan |
|---|---|---|
| `ChangeNotifierProvider` | `lib/main.dart` | Menyediakan satu instance `TaskProvider` ke seluruh widget tree |
| `Consumer<TaskProvider>` | `lib/screens/task_list_page.dart` (`TaskList`) | Rebuild daftar setiap `notifyListeners()` dipanggil |
| `Selector<TaskProvider, …>` | `lib/screens/task_list_page.dart` (`TaskSummary`) | Rebuild ringkasan hanya saat angka Total/Selesai/Belum berubah |
| `context.read<TaskProvider>()` | `lib/screens/task_list_page.dart` | Memanggil method provider tanpa rebuild (untuk callback) |
| `ChangeNotifier` | `lib/providers/task_provider.dart` | Business logic: tambah, toggle, hapus, hitung |

`setState` hanya dipakai di dalam `TaskForm` untuk `TextEditingController` dan pesan error — itu state milik widget, bukan data aplikasi.

## Struktur Proyek

```
lib/
├── main.dart                     # ChangeNotifierProvider + MaterialApp
├── models/
│   └── task.dart                 # Model Task: id, title, isDone (immutable)
├── providers/
│   └── task_provider.dart        # TaskProvider extends ChangeNotifier
├── screens/
│   └── task_list_page.dart       # TaskListPage, TaskSummary (Selector), TaskList (Consumer)
└── widgets/
    └── task_tile.dart            # TaskForm, TaskTile (checkbox + tombol hapus)
test/
└── widget_test.dart              # Unit test provider + widget test UI
```

## Model & Provider

### `Task` (`lib/models/task.dart`)

| Properti | Tipe | Keterangan |
|---|---|---|
| `id` | `String` | Identitas unik tugas |
| `title` | `String` | Judul tugas |
| `isDone` | `bool` | Status selesai (default `false`) |

Immutable — perubahan dibuat lewat `copyWith()`, sehingga `Selector` bisa membandingkan dengan `==`.

### `TaskProvider` (`lib/providers/task_provider.dart`)

| Anggota | Tipe | Keterangan |
|---|---|---|
| `tasks` | `List<Task>` | Daftar tugas read-only (`List.unmodifiable`) |
| `addTask(String title)` | `Task?` | Menambah tugas; mengembalikan `null` bila judul kosong |
| `toggleTask(String id)` | `void` | Membalik status selesai; no-op bila id tidak ada |
| `deleteTask(String id)` | `void` | Menghapus tugas; no-op bila id tidak ada |
| `totalCount` | `int` | Jumlah semua tugas |
| `completedCount` | `int` | Jumlah tugas selesai |
| `activeCount` | `int` | Jumlah tugas belum selesai |

Setiap mutasi mengganti `_tasks` dengan list baru lalu memanggil `notifyListeners()`.

## Alur Data

```
TaskForm (input) ──► TaskProvider.addTask() ──► notifyListeners()
                                                     │
                        TaskSummary (Selector) ◄─────┤
                        TaskList (Consumer)   ◄─────┘
                                                     │
     TaskTile (checkbox / hapus) ──► toggleTask / deleteTask ──┘
```

## Requirement

- Flutter SDK 3.x (proyek diuji dengan Flutter 3.47.9, Dart `^3.13.7`)
- Android Studio / VS Code dengan extension Flutter
- Emulator Android atau perangkat fisik
- Package `provider: ^6.1.2`

## Instalasi & Menjalankan

```bash
# 1. Clone repository
git clone <url-repository-kamu>
cd tugas_praktikum_3

# 2. Ambil dependency
flutter pub get

# 3. Cek perangkat yang tersedia
flutter devices

# 4. Jalankan aplikasi
flutter run
```

Menjalankan di perangkat tertentu:

```bash
flutter run -d emulator-5554   # Android
flutter run -d windows         # Desktop
flutter run -d chrome          # Web
```

### Menjalankan dari VS Code

1. Buka folder proyek di VS Code.
2. Pilih device di bottom bar (mis. `sdk gphone64 x86 64 (emulator-5554)`).
3. Tekan `F5` (Start Debugging).
4. Simpan file `.dart` dengan `Ctrl+S` untuk hot reload.

## Menjalankan Test

```bash
flutter test
```

Mencakup:
- `TaskProvider`: tambah tugas (termasuk judul kosong), toggle, hapus, hitungan, jumlah notifikasi.
- Widget: tambah → centang → hapus memperbarui UI tanpa `setState`, pesan saat daftar kosong, dan `ChangeNotifierProvider` terdaftar di `MyApp`.

```bash
flutter analyze
```

## Pengujian Manual

1. Tekan **Tambah** dengan judul kosong → muncul pesan error, tugas tidak ditambahkan.
2. Isi judul lalu tekan **Tambah** → tugas muncul, angka Total dan Belum bertambah.
3. Centang tugas → judul tercoret, angka Selesai dan Belum berubah, Total tetap.
4. Tekan ikon hapus → tugas hilang, semua angka berkurang.
5. Hapus semua tugas → muncul pesan "Belum ada tugas. Tambahkan tugas pertamamu.".

## Catatan

- Data belum persisten: menutup aplikasi akan menghapus semua tugas.
- ID tugas memakai counter lokal (`task-0`, `task-1`, …). Ganti dengan UUID/timestamp bila data mulai dipersistenkan.

## Author

Nama: Gavin Afriel Permana
NIM: 240510005
Mata Kuliah: Advanced Mobile Programming — Praktikum 3
