# Task Tracker App — Flutter

Aplikasi mobile manajemen task, dibangun sebagai Technical Test Fullstack Developer (Flutter focus).

---

## Cara Menjalankan Project

### Prasyarat

- Flutter SDK **3.12+**
- Dart SDK **3.12+**
- Android emulator / physical device
- Backend (Golang) sudah berjalan di port **8080**

---

### Menjalankan Backend

Backend menggunakan **Golang + Gin**. Ada dua cara menjalankannya:

#### Opsi A — In-memory (tanpa database, cocok untuk dev lokal)

```bash
cd backend
go run main.go
```

Server otomatis jalan di `http://localhost:8080`. Data hilang saat server restart.

#### Opsi B — Docker + PostgreSQL (persistent)

```bash
cd backend
docker-compose up --build
```

Docker akan menjalankan dua container:
- `task-tracker-api` → API Golang di port `8080`
- `task-tracker-db` → PostgreSQL di port `5433`

---

### Menjalankan Flutter App

#### 1. Install dependencies

```bash
cd frontend/task_tracker_app
flutter pub get
```

#### 2. Konfigurasi Base URL

Buka `lib/core/constants/app_constants.dart`:

```dart
// Android emulator — 10.0.2.2 = localhost mesin host
static const String baseUrl = 'http://10.0.2.2:8080/api/v1';

// Physical device — ganti dengan IP mesin yang menjalankan backend
// static const String baseUrl = 'http://192.168.x.x:8080/api/v1';
```

#### 3. Jalankan app

```bash
flutter run
```

#### 4. Jalankan tests

```bash
flutter test
```

#### 5. Jalankan analyzer

```bash
flutter analyze
```

---

## Arsitektur

App menggunakan **feature-first layered architecture**:

```
lib/
├── main.dart
├── core/                            # Shared — dipakai lintas fitur
│   ├── constants/
│   │   ├── app_assets.dart          # Path asset (logo)
│   │   └── app_constants.dart       # Base URL, timeout, cache key
│   ├── error/app_exception.dart     # Unified exception type
│   ├── network/dio_client.dart      # Dio singleton + interceptor
│   ├── theme/
│   │   ├── app_colors.dart          # Semua warna
│   │   └── app_theme.dart           # ThemeData Material 3
│   ├── utils/
│   │   └── datetime_extension.dart  # DateTime formatting extension
│   └── widgets/                     # Reusable global widgets
│       ├── app_button.dart
│       ├── app_error_widget.dart
│       ├── app_loading_widget.dart  # Shimmer skeleton
│       ├── app_text_field.dart
│       ├── empty_state_widget.dart
│       └── status_badge.dart
└── features/
    ├── splash/
    │   └── presentation/
    │       ├── pages/
    │       │   └── splash_page.dart
    │       ├── providers/
    │       │   └── splash_providers.dart # Startup timer provider
    │       └── widgets/
    │           ├── splash_background.dart
    │           ├── splash_branding.dart
    │           └── splash_credits.dart
    └── tasks/
        ├── data/
        │   ├── models/task_model.dart              # JSON ↔ TaskEntity
        │   └── repositories/task_repository_impl.dart  # Network-first + cache
        ├── domain/
        │   ├── entities/task_entity.dart           # Pure Dart entity
        │   ├── repositories/task_repository.dart   # Abstract interface
        │   │   ├── usecases/                           # 1 file per use case (create, get, detail, update, delete)
        └── presentation/
            ├── notifiers/               # Business logic dipisah dari provider
            │   ├── task_list_notifier.dart
            │   ├── task_ui_notifier.dart
            │   └── add_task_notifier.dart
            ├── providers/
            │   └── task_providers.dart  # Semua provider declarations
            ├── pages/                   # View only — zero business logic
            │   ├── task_list_page.dart
            │   └── task_detail_page.dart
             └── widgets/                 # Reusable per-feature widgets
                 ├── task_app_bar.dart
                 ├── task_list_view.dart
                 ├── task_card.dart
                 ├── task_card_wrapper.dart   # Wrapper logic + dialog delete
                 ├── task_action_sheet.dart    # Bottom sheet aksi cepat (Long press)
                 ├── pagination_footer.dart    # Footer loading & count pagination
                 ├── stat_chip.dart
                 ├── section_label.dart
                 ├── meta_tile.dart
                 ├── field_label.dart
                 ├── add_task_bottom_sheet.dart
                 ├── task_detail_description_box.dart
                 ├── task_detail_hero_app_bar.dart
                 ├── task_detail_meta_card.dart
                 └── task_detail_toggle_button.dart
```

### Dependency direction

```
presentation  ──►  domain  ◄──  data
```

`domain` adalah pure Dart — tidak ada dependency ke Flutter, Dio, atau library apapun. Semua use case bisa ditest secara isolated hanya dengan mock repository.

---

## State Management — Riverpod

### Kenapa Riverpod?

| Kriteria | Provider | Bloc | **Riverpod** |
|---|---|---|---|
| Compile-safe | ✗ | ✓ | ✓ |
| Tanpa BuildContext | ✗ | ~ | ✓ |
| Boilerplate | Rendah | Tinggi | Rendah |
| Testability | ~ | ✓ | ✓ |

Riverpod dipilih karena: compile-safe, tidak bergantung `BuildContext`, boilerplate rendah dibanding Bloc, dan mudah di-override saat testing via `ProviderScope`.

### Provider yang diimplementasikan

```dart
// Domain state
taskListProvider           // AsyncNotifierProvider — list + loading/error
taskDetailProvider         // FutureProvider.family — single task by ID

// UI state (zero setState di pages)
taskUpdatingProvider       // NotifierProvider<Set<String>> — per-card spinner
toggleTaskStatusProvider   // AsyncNotifierProvider        — status toggle operation lifecycle
deleteTaskProvider         // AsyncNotifierProvider        — delete task operation lifecycle
taskVisibleCountProvider   // NotifierProvider<int>        — pagination count
addTaskProvider            // AsyncNotifierProvider        — form submit lifecycle
appStartupProvider         // FutureProvider               — splash screen timer
```

### Pemisahan logic dan view

Setiap page adalah **pure view** (`ConsumerWidget`). Tidak ada business logic di dalam widget tree — semua ada di `Notifier` classes. Pages hanya memanggil `ref.read(...notifier).method()` dan merender `AsyncValue`.

---

## Koneksi Backend

Backend: **Golang + Gin framework**, port `8080`.

| Endpoint | Method | Keterangan |
|---|---|---|
| `/api/v1/tasks` | GET | Fetch semua task |
| `/api/v1/tasks/:id` | GET | Fetch detail satu task |
| `/api/v1/tasks` | POST | Buat task baru |
| `/api/v1/tasks/:id/status` | PATCH | Update status task |
| `/api/v1/tasks/:id` | DELETE | Hapus task |

Flutter terhubung via `DioClient` singleton. Semua error (network, timeout, 4xx/5xx) dikemas menjadi `AppException` melalui Dio interceptor dan ditampilkan di UI dengan tombol retry.

### Offline support

- Setiap GET /tasks berhasil → data disimpan ke `SharedPreferences`
- Saat network tidak tersedia → data stale dari cache ditampilkan otomatis
- Mutasi (POST/PATCH) saat offline → langsung error, tidak di-cache

---

## Fitur

| Fitur | Status |
|---|---|
| Task list dari API | ✅ |
| Shimmer skeleton loading | ✅ |
| Empty state dengan logo | ✅ |
| Error state + retry | ✅ |
| Pull-to-refresh | ✅ |
| Infinite scroll / pagination | ✅ |
| Stats header (progress + chips) | ✅ |
| Add task dengan validasi form | ✅ |
| Task detail page | ✅ |
| Toggle status Done / Pending | ✅ (Checkbox, detail page, & context menu) |
| Hapus task (Delete Task) | ✅ (Detail page & long press context menu) |
| Per-card loading spinner | ✅ |
| Local caching + offline support | ✅ |

---

## Tech Stack

| Layer | Teknologi |
|---|---|
| Frontend | Flutter 3.12+, Dart 3.12+ |
| State management | Riverpod 2.6.1 |
| HTTP client | Dio 5.7.0 |
| Local cache | SharedPreferences 2.3.3 |
| Backend | Golang + Gin |
| Database | PostgreSQL (Docker) / In-memory |
| Containerization | Docker + docker-compose |

---

## Dependensi Flutter

| Package | Versi | Kegunaan |
|---|---|---|
| flutter_riverpod | 2.6.1 | State management |
| riverpod_annotation | 2.6.1 | Code generation support |
| dio | 5.7.0 | HTTP client |
| shared_preferences | 2.3.3 | Local caching |
| mocktail | 1.0.5 | Mock untuk unit test |
