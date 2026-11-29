# Portfolio Mobile App - Rayhan Fairuz Aqram

[![CI](https://github.com/rayyouw/myportofolio-mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/rayyouw/myportofolio-mobile/actions/workflows/main.yaml)

**Nama** : Rayhan Fairuz Aqram <br>
**NPM** : 2506586186 <br>
**Kelas** : PBP D <br>
**Tautan GitHub** : [https://github.com/rayyouw/myportofolio-mobile](https://github.com/rayyouw/myportofolio-mobile) <br>
**Backend Django (DRF)** : [https://github.com/rayyouw/myportofolio](https://github.com/rayyouw/myportofolio) <br>
**API yang di-deploy** : [https://rayhan-fairuz51-myportofolio.pws.cs.ui.ac.id/api/v1/](https://rayhan-fairuz51-myportofolio.pws.cs.ui.ac.id/api/v1/) <br>

---

# 1. Documentation

### Deskripsi Proyek
Proyek ini adalah aplikasi mobile portofolio pribadi berbasis Flutter yang dikembangkan secara bertahap pada mata kuliah Pemrograman Berbasis Platform (CSGE602022), Fakultas Ilmu Komputer, Universitas Indonesia. Aplikasi ini merupakan perluasan dari website portofolio Django ke platform mobile.

### Cara Menjalankan (Setup)
```bash
git clone https://github.com/rayyouw/myportofolio-mobile.git
cd myportofolio-mobile
flutter pub get

# File *.g.dart (kode JSON hasil generate) tidak di-commit, jadi wajib di-generate dulu.
# Ulangi perintah ini setiap kali mengubah file di lib/models/.
dart run build_runner build --delete-conflicting-outputs

dart format --output=none --set-exit-if-changed .   # cek format
flutter analyze                                      # harus "No issues found!"
flutter test                                         # unit test dan widget test
```

**Menjalankan backend Django secara lokal** (repo [rayyouw/myportofolio](https://github.com/rayyouw/myportofolio)):
```bash
python manage.py migrate
python manage.py createsuperuser   # hanya superuser (pemilik portofolio) yang boleh POST/DELETE
python manage.py runserver
```

**Menjalankan aplikasi Flutter.** Alamat backend diatur dengan `--dart-define=API_BASE_URL=...` (lihat `lib/config.dart`):
```bash
# Android emulator: default http://10.0.2.2:8000 (localhost milik PC dilihat dari emulator)
flutter run

# Chrome / Web terhadap Django lokal
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

# Terhadap backend yang sudah di-deploy di PWS
flutter run --dart-define=API_BASE_URL=https://rayhan-fairuz51-myportofolio.pws.cs.ui.ac.id

# Build APK rilis (sama seperti job build_apk di CI)
flutter build apk --release --dart-define=API_BASE_URL=https://rayhan-fairuz51-myportofolio.pws.cs.ui.ac.id
```
Saat aplikasi berjalan, tekan `r` untuk hot reload dan `R` untuk hot restart. APK rilis juga bisa diunduh dari artifact `app-release-apk` pada tab **Actions** di GitHub.

**Endpoint yang dipakai aplikasi:**

| Method | Endpoint | Autentikasi |
| --- | --- | --- |
| `POST` | `/api/v1/auth/token/` | username dan password, mengembalikan token |
| `POST` | `/api/v1/auth/logout/` | `Authorization: Token <key>`, menghapus token di server |
| `GET` | `/api/v1/projects/`, `/api/v1/education/` | publik |
| `POST` | `/api/v1/projects/`, `/api/v1/education/` | token superuser |
| `DELETE` | `/api/v1/education/<id>/` | token superuser |

**Cara menguji end-to-end:** buka *View Education* tanpa login (daftar tetap tampil). Tekan *Add Education* dan aplikasi akan meminta login. Simpan entri baru, lalu cek halaman Education di web Django. Untuk menguji `401`, login di Flutter, hapus token user di Django Admin (*Auth Token > Tokens*), lalu tekan *Save*. Aplikasi akan menghapus sesi, menampilkan pesan sesi habis, dan meminta login lagi. Setelah login, data dikirim ulang.

### Struktur Proyek
```
lib/
├── main.dart                     # titik masuk, tema, MultiProvider (ApiClient + AuthState)
├── config.dart                   # API_BASE_URL dari --dart-define
├── models/                       # Project dan Education (@JsonSerializable, *.g.dart di-generate), Skill
├── services/
│   ├── api_client.dart           # HTTP ke DRF, melempar ApiException untuk respons non-2xx
│   └── auth_state.dart           # ChangeNotifier yang menyimpan token
├── state/skill_store.dart        # daftar Skill lokal (belum terhubung API)
├── utils/                        # validators.dart dan formatters.dart
├── screens/                      # menu, login, project_*, education_* (form, list, detail), skill_*
└── widgets/                      # left_drawer, project_card, auth_guard, education_card, form_text_field, date_field
test/                             # unit test (model, ApiClient, validator) dan widget test dengan MockClient
.github/workflows/main.yaml       # CI: very_good_workflows + build APK rilis
```

---
### Perkembangan Mingguan (Weekly Progress)

#### **Tutorial 08: Basic Flutter**
- Menyiapkan lingkungan pengembangan (Flutter SDK dan IDE) dan membuat proyek `myportofolio_mobile`.
- Memisahkan widget halaman utama ke `lib/menu.dart` dari file bootstrap `lib/main.dart`.
- Mengubah `MyHomePage` menjadi `StatelessWidget`.
- Menyusun widget `InfoCard` dan `ItemCard` beserta model `ItemHomepage`.

#### **Tugas 7: Basic Flutter**
- Mengganti data contoh dengan identitas pemilik portofolio (NPM, nama, dan kelas) pada 3 `InfoCard`.
- Menambahkan atribut `Color color` pada model `ItemHomepage` sehingga warna kartu ditentukan oleh data, bukan oleh rantai `if-else` di widget.
- Membuat 5 `ItemCard` dengan ikon dan warna berbeda: View Projects (biru), Add Project (hijau), View Skills (oranye), View Education (ungu), dan Logout (merah).
- Menampilkan `SnackBar` bertuliskan "You pressed the [Button Name] button!" ketika tombol ditekan, dengan warna latar sesuai tombol.
- Membungkus halaman dengan `SingleChildScrollView` agar tidak overflow pada layar kecil.
- Menambahkan doc comment pada `ItemHomepage`, `MyHomePage`, `InfoCard`, dan `ItemCard`.
- Memperbarui widget test agar memverifikasi identitas baru dan SnackBar.
- `flutter analyze` menampilkan *No issues found* dan `flutter test` lulus.

#### **Tutorial 09: Navigation, Layouts, Forms, and Input Elements**
- Membuat `LeftDrawer` (header, Home, Add Project) dan memasangnya pada halaman utama dan form.
- Membuat `ProjectFormPage` dengan `Form`, `GlobalKey<FormState>`, `TextFormField`, `DropdownButtonFormField`, validasi, dan `AlertDialog` ringkasan.
- Menambahkan navigasi `Navigator.push()` dari kartu Add Project dan `pushReplacement()` dari drawer.
- Refactor struktur: `screens/` untuk halaman dan `widgets/` untuk komponen (`ItemCard` dipindah ke `project_card.dart`).

#### **Tugas 8: Navigation, Layouts, Forms, and Input Elements**
Bagian portofolio yang dipilih adalah **Education**.
- **Form baru** `lib/screens/education_form.dart` (`StatefulWidget`, `Form`, `GlobalKey<FormState>`) dengan 7 input: institusi (`TextFormField`), jenjang (`DropdownButtonFormField`), jurusan, tanggal mulai dan selesai (`showDatePicker()`), IPK (keyboard angka), dan deskripsi.
- **Validasi** sesuai aturan model: wajib isi dan tidak boleh hanya spasi, batas panjang, IPK 0.00-4.00, tanggal wajib dipilih, dan tanggal selesai tidak boleh sebelum tanggal mulai.
- **Navigasi**: kartu *Add Education* di Home (`Navigator.push()`), serta opsi *Add Education* dan *View Education* di drawer. Drawer yang sama dipakai di semua halaman, dan opsi *Home* mengembalikan pengguna ke halaman utama.
- **Dialog ringkasan** menampilkan seluruh data setelah validasi lolos, dengan tombol *OK* dan *View List*.
- **Fitur tambahan**: checkbox "Still studying here" (menonaktifkan tanggal selesai), tombol *Reset*, konfirmasi *Discard changes?* saat keluar dengan input yang belum disimpan (`PopScope`), halaman daftar `EducationListPage` dengan hapus entri (state dibagikan melalui `ChangeNotifier`), dan validasi URL pada form Add Project.
- **Kualitas kode**: validasi dipisah ke `Validators` (dipakai oleh kedua form), widget bersama `FormTextField` dan `DateField`, serta doc comment pada kelas baru.
- **Pengujian**: `test/validators_test.dart` (unit test) dan `test/education_form_test.dart` (validasi, dialog, checkbox, konfirmasi keluar, navigasi kartu dan drawer). `flutter analyze` menampilkan *No issues found* dan `flutter test` lulus.


#### **Tutorial 10: Backend Integration, Authentication, and CI/CD**
- Menambahkan dependensi `http`, `provider`, `json_annotation`, `build_runner`, dan `json_serializable`, izin `INTERNET` Android, serta `API_BASE_URL` di `lib/config.dart`.
- Model `Project` dengan `@JsonSerializable(fieldRename: FieldRename.snake)`. File `*.g.dart` di-generate, di-*ignore* di `.gitignore`, dan dikecualikan di `analysis_options.yaml`.
- `ApiClient` (GET dan POST project, login token, logout) dan `AuthState` (`ChangeNotifier`) disediakan lewat `MultiProvider`.
- `LoginScreen`, `ensureLoggedIn(context)`, daftar dan detail project dari API, serta form Add Project yang mengirim `POST` dengan `Authorization: Token <key>`.
- Workflow GitHub Actions `.github/workflows/main.yaml` (job `build` dengan `very_good_workflows` dan job `build_apk` yang mengunggah artifact `app-release-apk`).

#### **Tugas 9: Flutter Backend Integration, Authentication, and CI/CD**
Bagian portofolio yang diintegrasikan adalah **Education** (lanjutan form Tugas 8).
- **Backend** ([rayyouw/myportofolio](https://github.com/rayyouw/myportofolio)): `EducationSerializer` dan endpoint `/api/v1/education/` (GET publik, POST hanya superuser) serta `/api/v1/education/<id>/` (GET, PUT/PATCH, DELETE), dengan `TokenAuthentication` dan `SessionAuthentication`. Ada 10 test API baru (baca publik, 401 tanpa token atau token salah, 403 untuk non-owner, validasi, DELETE, PATCH).
- **Model JSON**: `lib/models/education.dart` mengikuti serializer Django (`institution`, `degree`, `period`, `courses`, `thumbnail`, `order`). `id` memakai `@JsonKey(includeToJson: false)`, sedangkan `courses`, `thumbnail`, dan `order` memiliki nilai default.
- **ApiClient**: `getEducation()` (publik), `createEducation()` dan `deleteEducation()` (mengirim `Authorization: Token <key>`). Respons non-2xx dilempar sebagai `ApiException`.
- **List Screen** `education_list_screen.dart`: `FutureBuilder` dengan `Future` yang dibuat di `initState()`, `RefreshIndicator`, serta state loading, error (dengan tombol **Retry**), dan kosong. Tombol *Add Education* meminta login, dan daftar otomatis dimuat ulang setelah entri ditambah atau dihapus.
- **Detail Screen** `education_detail_screen.dart`: menampilkan semua field (logo, institusi, gelar, periode, daftar course sebagai `Chip`, URL thumbnail, urutan).
- **Form** Tugas 8 di-refactor: membuka form (kartu Home, drawer, tombol di list) dan menyimpan data wajib login lewat `ensureLoggedIn(context)`. Periode disusun dari date picker dan checkbox "Still studying here" (contoh: `2025 - Now`), dan course diisi dipisah koma. Data dikirim dengan `POST` memakai token dari `AuthState`.
- **Penanganan error**: helper `runAuthenticated()` di `auth_guard.dart`. Jika server membalas `401`, sesi dihapus, `SnackBar` "session expired" ditampilkan, layar login dibuka lagi, dan request diulang sekali setelah login berhasil. Error `400`, `403`, dan masalah jaringan ditampilkan sebagai `SnackBar` merah. Setelah berhasil, dialog konfirmasi menawarkan *Add Another* atau *View List* (daftar yang baru dimuat ulang).
- **Fitur tambahan**: `DELETE` terautentikasi dari halaman detail (dengan dialog konfirmasi, hanya muncul saat login) dan endpoint PATCH/PUT di backend.
- **Pengujian** (60 test): unit test model dan `ApiClient` dengan `MockClient` (snake_case, `id` tidak dikirim, UTF-8, header token, `ApiException` untuk 401 dan 500), serta widget test untuk list (loading, error dan Retry, kosong, pull-to-refresh, tidak fetch ulang saat rebuild, tambah lalu refresh, hapus) dan form (validasi, isi body POST, periode "Now", 401 lalu login ulang dan kirim ulang, batal login, 403, konfirmasi keluar, guard di kartu dan drawer). `dart format --set-exit-if-changed`, `flutter analyze`, dan `flutter test` lulus tanpa isu.
- **CI/CD**: badge status GitHub Actions di bagian atas README.

---

# 2. Reflective Questions

### Assignment 7

1. **Jelaskan apa itu widget tree pada Flutter dan bagaimana hubungan parent-child bekerja antar widget!**

   *Widget tree* adalah struktur pohon dari seluruh widget yang menyusun tampilan aplikasi. Setiap widget dapat memiliki satu atau lebih widget anak (*child/children*), dan widget tersebut menjadi *parent* bagi anaknya. Akar pohon adalah widget yang diberikan ke `runApp()`, yaitu `MyApp`, yang bercabang ke `MaterialApp`, lalu `Scaffold`, kemudian `AppBar` dan `body`, dan seterusnya. Pada hubungan parent-child, parent memberikan batasan ukuran (*constraints*) dan menentukan posisi anaknya, sedangkan anak menentukan ukurannya sendiri di dalam batasan tersebut. Data dan tema juga mengalir dari parent ke turunannya. Ketika state berubah, Flutter hanya membangun ulang bagian pohon yang terdampak.

2. **Sebutkan seluruh widget yang digunakan pada proyek ini dan jelaskan fungsinya!**

   - `MaterialApp`: root aplikasi yang mengatur tema, judul, dan halaman awal (`home`).
   - `Scaffold`: kerangka halaman Material Design (app bar dan body).
   - `AppBar`: bilah judul di bagian atas halaman.
   - `Text`: menampilkan teks.
   - `SingleChildScrollView`: membuat konten dapat di-scroll agar tidak overflow.
   - `Padding`: memberi jarak di sekeliling widget.
   - `Column` dan `Row`: menyusun anak secara vertikal dan horizontal.
   - `Center`: menengahkan anaknya.
   - `SizedBox`: memberi jarak atau ukuran tetap.
   - `GridView.count`: menampilkan item dalam grid dengan jumlah kolom tetap (3 kolom).
   - `Card`: kartu dengan elevasi yang membungkus isi `InfoCard`.
   - `Container`: pembungkus dengan ukuran dan padding.
   - `Material`: permukaan Material dengan warna dan sudut membulat untuk `ItemCard`.
   - `InkWell`: area yang dapat disentuh dengan efek ripple dan callback `onTap`.
   - `Icon`: menampilkan ikon.
   - `SnackBar` dan `ScaffoldMessenger`: menampilkan pesan singkat di bagian bawah layar.
   - Widget buatan sendiri: `MyApp` (root), `MyHomePage` (halaman utama), `InfoCard` (kartu identitas), dan `ItemCard` (kartu tombol aksi).

3. **Apa fungsi `MaterialApp`? Jelaskan mengapa widget ini sering digunakan sebagai widget root!**

   `MaterialApp` membungkus aplikasi dengan fitur-fitur Material Design, seperti tema (`ThemeData`), `Navigator` untuk routing antarhalaman, lokalisasi, dan judul aplikasi. Widget seperti `Scaffold`, `AppBar`, `SnackBar`, dan `ScaffoldMessenger` membutuhkan `MaterialApp` sebagai ancestor agar dapat berfungsi. Karena itu `MaterialApp` umum dipakai sebagai root: seluruh widget di bawahnya otomatis mendapat tema dan layanan yang konsisten tanpa konfigurasi manual.

4. **Jelaskan perbedaan antara `StatelessWidget` dan `StatefulWidget`! Kapan kita memilih salah satunya?**

   `StatelessWidget` tidak menyimpan state yang berubah. Tampilannya hanya bergantung pada properti yang diberikan oleh parent, sehingga tidak berubah dengan sendirinya. `StatefulWidget` memiliki objek `State` yang bertahan antar rebuild, dan tampilannya dapat diperbarui dengan memanggil `setState()`. Pilih `StatelessWidget` untuk tampilan statis, seperti `InfoCard`, `ItemCard`, dan `MyHomePage` pada proyek ini. Pilih `StatefulWidget` ketika tampilan harus berubah akibat interaksi atau data, misalnya counter, input form, checkbox, atau animasi.

5. **Apa itu `BuildContext` dan mengapa penting pada Flutter? Bagaimana penggunaannya di dalam method `build`?**

   `BuildContext` adalah penanda lokasi sebuah widget di dalam widget tree. Melalui context, widget dapat mencari ancestor-nya dan membaca data dari pohon di atasnya. Pada proyek ini, `Theme.of(context)` dipakai untuk mengambil warna tema, `MediaQuery.of(context)` untuk mengambil lebar layar pada `InfoCard`, dan `ScaffoldMessenger.of(context)` untuk menampilkan `SnackBar` pada `ItemCard`. Context diberikan Flutter sebagai parameter `build(BuildContext context)`, sehingga setiap widget mengetahui posisinya di pohon dan dapat mengakses layanan milik ancestor-nya.

6. **Jelaskan konsep hot reload pada Flutter dan perbedaannya dengan hot restart! Kapan kita tidak bisa mengandalkan hot reload?**

   *Hot reload* menyuntikkan kode yang berubah ke Dart VM yang sedang berjalan lalu membangun ulang widget tree tanpa menghilangkan state aplikasi, sehingga prosesnya sangat cepat. *Hot restart* memuat ulang seluruh kode dan mereset state ke kondisi awal (`main()` dijalankan lagi), tetapi tidak perlu build ulang penuh. Hot reload tidak cukup dan kita harus melakukan hot restart ketika mengubah `main()`, mengubah nilai variabel global atau `static` yang sudah terinisialisasi, mengubah enum atau tipe, atau mengubah `StatelessWidget` menjadi `StatefulWidget`. Full restart (stop lalu run ulang) diperlukan ketika mengubah kode native Android/iOS, menambah dependensi pada `pubspec.yaml`, mengubah aset, atau mengubah konfigurasi dan izin platform.

### Assignment 8

1. **Jelaskan perbedaan `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`. Method mana yang membuka form dari kartu aksi? Bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama?**

   Navigator mengelola halaman (*route*) sebagai sebuah *stack*. `push()` menambahkan route baru di atas stack sehingga halaman sebelumnya tetap ada di bawahnya dan pengguna dapat kembali. `pop()` membuang route teratas dan menampilkan route di bawahnya. `pushReplacement()` mengganti route teratas dengan route baru, sehingga halaman lama hilang dari stack dan tidak bisa dikembalikan dengan tombol Back. Kartu aksi *Add Education* memakai `Navigator.push()` agar pengguna dapat kembali ke Home dengan tombol Back sistem. Opsi *Home* di drawer memakai `pushReplacement()` dengan `MaterialPageRoute(builder: (context) => MyHomePage())`. Form saat itu digantikan oleh halaman utama sehingga stack tidak menumpuk halaman setiap kali pengguna berpindah lewat drawer. Ini juga berguna di Chrome yang tidak punya tombol Back sistem.

2. **Bagaimana susunan `Scaffold`, `AppBar`, dan `Drawer` menjaga struktur halaman tetap konsisten? Berikan satu contoh warna tema yang dipakai di lebih dari satu halaman.**

   `Scaffold` adalah kerangka standar setiap halaman: `appBar` untuk judul, `drawer` untuk menu samping, dan `body` untuk isi. Karena semua halaman (Home, Add Project, Add Education, daftar Education) memakai kerangka yang sama dan menyisipkan `LeftDrawer` yang sama, pengguna selalu menemukan navigasi di tempat yang sama dan perilaku menu tidak berubah. Perubahan menu cukup dilakukan di satu file. Contoh warna tema: `Colors.indigo` dipakai sebagai warna `AppBar` pada form Add Project, form Add Education, dan daftar Education, sebagai latar `DrawerHeader`, serta pada tombol *Save*. Halaman utama memakai `colorScheme.primary`, yang diturunkan dari seed indigo yang sama pada `ThemeData`.

3. **Mengapa layout ini dipilih untuk form? Jelaskan fungsi widget spasi dan scroll saat ruang layar terbatas.**

   Form disusun sebagai `Column` di dalam `SingleChildScrollView`, dan setiap input dibungkus `Padding` agar jaraknya seragam. `Column` cocok karena field ditumpuk dari atas ke bawah. `SingleChildScrollView` membuat seluruh field dan tombol *Save* tetap bisa dijangkau pada layar sempit atau saat keyboard terbuka. Tanpa itu, `Column` akan *overflow*. `keyboardDismissBehavior: onDrag` menutup keyboard ketika form digulir. `Padding` dan `SizedBox` memberi jarak agar input tidak menempel. Tombol *Reset* dan *Save* diletakkan dalam `Row` di tengah. Pada halaman daftar dipakai `ListView.builder` dengan padding bawah agar kartu terakhir tidak tertutup tombol *Add Education*.

4. **Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat Save ditekan? Berikan satu contoh nilai yang ditolak form dan jelaskan mengapa memilih widget input atau tipe keyboard saja tidak cukup.**

   `GlobalKey<FormState>` yang dipasang pada `Form` memberi akses ke `FormState` dari luar widget, sehingga tombol Save dapat memanggil `validate()` dan `reset()`. Setiap `TextFormField` memiliki `validator` yang mengembalikan `null` jika nilai valid atau pesan error jika tidak. Ketika *Save* ditekan, `validate()` menjalankan semua `validator` dan menampilkan pesan error di bawah field yang bermasalah. Fungsi ini mengembalikan `true` hanya jika semuanya valid, dan baru saat itu data disimpan dan dialog ditampilkan. Contoh nilai yang ditolak: IPK `4.5` (di luar rentang 0.00-4.00), nama institusi `"   "` (hanya spasi), atau tanggal selesai yang lebih awal dari tanggal mulai. Memilih widget atau tipe keyboard saja tidak cukup karena itu hanya memengaruhi cara pengguna mengetik. Keyboard angka tetap mengizinkan `4.5` atau `9.99`, input dapat ditempel dari clipboard, dan pada web pengguna dapat mengetik apa saja. Aturan model hanya bisa dijamin oleh validasi eksplisit.


### Assignment 9

1. **Mengapa memakai `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim `Map<String, dynamic>` mentah dari widget? Jelaskan satu bug yang dicegah pada model bagian Anda.**

   Dengan model bertipe, bentuk data API ditulis sekali di `lib/models/education.dart`, dan kode `fromJson`/`toJson` di-generate oleh `build_runner`. Widget hanya bekerja dengan objek `Education` yang field-nya bertipe jelas (`String`, `List<String>`, `int`), sehingga salah ketik nama field atau tipe ditangkap compiler, bukan baru ketahuan di server. `FieldRename.snake` memetakan penamaan Dart (camelCase) ke penamaan Django (snake_case) secara otomatis, dan `includeToJson: false` membuat `id` hanya dibaca dari respons, tidak pernah dikirim. Pada model Education ada beberapa bug yang tercegah. (a) Jika `Map` ditulis manual di widget, mudah sekali menulis `'course'` alih-alih `'courses'`. DRF akan mengabaikan key yang tidak dikenal, sehingga entri tersimpan tanpa course tanpa error apa pun. (b) Tanpa `includeToJson: false`, objek hasil `fromJson` yang dikirim ulang akan membawa `"id": 4` ke `POST`. Di model ini `id` memang read-only, tetapi kebiasaan mengirim `id` berbahaya untuk endpoint lain dan membuat body tidak sesuai kontrak. Unit test `toJson omits the server-assigned id` memastikan ini. (c) `@JsonKey(defaultValue: '')` pada `thumbnail` dan `defaultValue: <String>[]` pada `courses` mencegah crash `type 'Null' is not a subtype of type 'String'` ketika data lama di Django berisi `null` atau field tidak dikirim.

2. **Mengapa `Future` untuk `FutureBuilder` dibuat di `initState()` dan bukan di `build()`, dan mengapa `ApiClient` melempar `ApiException` alih-alih mengembalikan `null` untuk respons non-2xx?**

   `build()` dapat dipanggil berkali-kali, misalnya saat `setState`, drawer dibuka, keyboard muncul, rotasi layar, atau provider berubah. Jika `getEducation()` dipanggil di `build()`, setiap rebuild membuat `Future` baru. Akibatnya request HTTP dikirim ulang, `FutureBuilder` kembali ke state loading (spinner berkedip), dan bisa terjadi loop atau beban server yang tidak perlu. Dengan membuatnya sekali di `initState()` dan menggantinya hanya lewat `_reload()` (Retry atau pull-to-refresh), request terjadi tepat saat dibutuhkan. Test `rebuilding the list does not refetch the data` memverifikasi hal ini. Untuk error, `null` tidak membawa informasi: pemanggil tidak bisa membedakan "kosong", "401", "403", atau "server mati", dan mudah lupa dicek sehingga muncul null error di tempat lain. `ApiException` membawa `statusCode` dan isi respons, otomatis diteruskan sebagai `snapshot.error` ke `FutureBuilder` (state error dan Retry), dan memungkinkan penanganan spesifik: `401` menghapus sesi dan meminta login ulang, `403` memberi tahu bahwa hanya pemilik yang boleh menulis, dan `400` menampilkan pesan validasi dari server. Exception juga tidak bisa diabaikan diam-diam seperti `null`.

3. **Bandingkan `SessionAuthentication` Django (Tutorial 04/07) dengan `TokenAuthentication` DRF (Tutorial 10). Mengapa `myportfolio_mobile` memakai `TokenAuthentication` tetapi `SessionAuthentication` tetap aktif di backend?**

   `SessionAuthentication` menyimpan status login di server (tabel session) dan mengirim `sessionid` lewat cookie yang otomatis dibawa browser. Karena cookie terkirim otomatis, request yang mengubah data wajib membawa token CSRF. Mekanisme ini cocok untuk halaman web Django yang di-render server dan untuk AJAX dari domain yang sama. `TokenAuthentication` memberi setiap user satu token acak (tabel `authtoken_token`) yang dikirim eksplisit di header `Authorization: Token <key>`. Klien mobile tidak punya cookie jar browser dan tidak memakai form HTML, sehingga header eksplisit lebih sederhana, tidak perlu CSRF karena header tidak dikirim otomatis oleh browser, dan mudah dicabut: logout menghapus token di server, dan menghapus token di Admin langsung membuat request berikutnya `401`. `SessionAuthentication` tetap aktif (urutan `DEFAULT_AUTHENTICATION_CLASSES`: token lalu session) karena website portofolio Django, Django Admin, Browsable API, dan fitur AJAX lama (misalnya modal edit dan star pada Awards) tetap memakai login session. Dengan dua kelas autentikasi, satu backend melayani web dan mobile sekaligus, dan DRF mencoba keduanya secara berurutan.

4. **Jelaskan peran job `build` (`very_good_workflows`) dan `build_apk` di `.github/workflows/main.yaml` (termasuk pemeriksaan yang dijalankan `very_good_workflows`). Mengapa file `*.g.dart` di-gitignore padahal CI membutuhkannya?**

   Job `build` memanggil reusable workflow `VeryGoodOpenSource/very_good_workflows/.github/workflows/flutter_package.yml@v2`. Workflow ini menyiapkan Flutter, menjalankan `flutter pub get`, lalu langkah `setup` yang saya isi `dart run build_runner build --delete-conflicting-outputs` untuk men-generate `*.g.dart`. Setelah itu dijalankan pemeriksaan kualitas: `dart format --set-exit-if-changed` (format harus rapi), `flutter analyze` (tanpa error, warning, atau lint), dan `very_good test --coverage` untuk menjalankan semua test sekaligus menghitung coverage. Batas minimum coverage dicek terhadap `min_coverage`, dengan `*.g.dart` dikecualikan lewat `coverage_excludes`. Job `build_apk` memakai `needs: build`, jadi hanya berjalan jika semua pemeriksaan lulus. Job ini melakukan checkout, setup Flutter, `pub get`, generate kode lagi (karena setiap job berjalan di mesin baru), `flutter build apk --release` dengan `--dart-define=API_BASE_URL` ke backend PWS, lalu mengunggah APK sebagai artifact `app-release-apk` yang bisa diunduh dari halaman run. `*.g.dart` di-gitignore karena file itu sepenuhnya turunan dari sumber (`education.dart` + versi `json_serializable`). Jika di-commit, file itu bisa basi ketika model diubah tetapi lupa di-generate ulang, menimbulkan diff besar yang tidak ditulis manusia dan konflik merge yang tidak perlu, serta bisa berbeda antar versi generator. Karena CI selalu men-generate ulang di langkah `setup` dan `Generate code`, yang di-analyze, di-test, dan di-build selalu kode yang konsisten dengan model terbaru, mirip `node_modules` atau file hasil build yang tidak di-commit.

---

# 3. AI Disclosure

### Tutorial 08 & Tugas 7
Saya menggunakan **Claude Code (Anthropic)** di VS Code sebagai bantuan selama mengerjakan tugas ini, dengan rincian sebagai berikut:

**Bagian yang dibantu AI:**
1. Menambahkan atribut `color` pada `ItemHomepage` dan menerapkan `item.color` pada `ItemCard`.
2. Menambahkan doc comment, tombol tambahan (View Skills dan View Education), `SingleChildScrollView`, serta `SnackBar` berwarna.

**Strategi prompting:** Saya memberikan instruksi yang jelas dan spesifik agar AI dapat membantu menyelesaikan tugas-tugas yang bersifat repetitif secara lebih efisien. Hasil yang diberikan kemudian diperiksa dan disesuaikan kembali agar tetap sesuai dengan kebutuhan proyek.

**Keterbatasan AI yang saya temukan**: AI awalnya tidak dapat menjalankan `flutter analyze` karena Flutter belum ada di `PATH`. Saya memasang Flutter dan memverifikasi hasilnya sendiri sebelum percaya pada klaim "tidak ada isu".

### Tutorial 09 & Tugas 8
Saya kembali menggunakan **Claude Code (Anthropic)** di VS Code. Pada tugas ini saya meminta AI membuat rencana (*outline*) terlebih dahulu berdasarkan rubrik, memilih bagian *Education* dan fitur tambahan, baru kemudian meminta implementasi.

**Bagian yang dibantu AI:**
1. Tutorial 09: `LeftDrawer`, `ProjectFormPage`, navigasi kartu dan drawer, serta refactor ke `screens/` dan `widgets/`.
2. Tugas 8: `EducationFormPage`, `EducationListPage`, model `Education`, `EducationStore` (`ChangeNotifier`), `Validators`, `FormTextField`, dan `DateField`.
3. Fitur tambahan: checkbox "Still studying here", tombol Reset, konfirmasi keluar dengan `PopScope`, dan validasi URL pada form project.
4. Unit test dan widget test, serta draf jawaban README.

**Strategi prompting:** (1) Saya menempelkan instruksi tutorial dan halaman tugas, lalu meminta outline untuk mencapai nilai 4/4 pada setiap kriteria rubrik. (2) Saya menentukan pilihan (section Education, fitur ekstra maksimal, commit langsung di `main`, jangan di-*push* dulu). (3) Saya meminta implementasi lengkap beserta pengujian, lalu memeriksa hasilnya.

**Keterbatasan AI dan perbaikan yang ditemukan:**
- Pada sesi sebelumnya AI mengira Flutter tidak tersedia karena tidak ada di `PATH` terminal. Kali ini AI menemukan Flutter di `C:\src\flutter`, sehingga `flutter analyze` dan `flutter test` benar-benar dijalankan.
- Widget test menemukan *overflow* 78 piksel pada `DrawerHeader` bawaan tutorial ketika teks membungkus. Perbaikannya adalah `FittedBox` untuk judul dan `maxLines: 2` untuk subjudul.
- Tutorial memakai `onChanged` untuk menyimpan nilai, sehingga `reset()` tidak mengosongkan variabel. Kode diganti dengan `TextEditingController` dan `clear()` saat form direset.
- `AppBar` yang memiliki `drawer` menampilkan ikon menu, bukan tombol Back. Karena itu kembali ke Home dilakukan lewat tombol Back sistem atau opsi *Home* di drawer.
- Tampilan sesungguhnya (bentuk date picker, tampilan di layar ponsel) tetap perlu diuji manual di Chrome atau emulator, karena AI hanya menguji lewat widget test.
- Draf jawaban refleksi saya baca ulang dan sesuaikan dengan kode yang benar-benar ada di proyek.


### Tutorial 10 & Tugas 9
Saya kembali menggunakan **Claude Code (Anthropic)** di VS Code.

**Bagian yang dibantu AI:**
1. Backend: `EducationSerializer`, view `education_list`/`education_detail`, URL, dan `tests_api_education.py`.
2. Flutter: model `Education` (`@JsonSerializable`), method `getEducation`/`createEducation`/`deleteEducation`, `EducationListScreen`, `EducationDetailScreen`, refactor `EducationFormPage`, helper `runAuthenticated()`, serta guard login di drawer dan kartu Home.
3. Fake backend `MockClient` dan seluruh test baru, serta draf README (setup, progres, jawaban refleksi).

**Strategi prompting:** Menempelkan halaman tutorial 10 dan menginstruksikan Claude untuk mengajari saya satu per satu checklist tugas yang harus diselesaikan

**Keterbatasan AI dan perbaikan yang ditemukan:**
- **Ketidaksesuaian data antar repo.** AI tidak bisa langsung "menyambungkan" form Tugas 8 karena model `Education` di Django (`degree`, `period`, `courses`, `thumbnail`) berbeda dengan form Flutter lama (`level`, `major`, IPK, tanggal). Field form akhirnya disesuaikan dengan model Django, dan IPK serta deskripsi dihapus karena tidak ada di backend. Format periode mengikuti data yang sudah ada (`2025 - Now`).
- **Endpoint Awards terkunci ke `SessionAuthentication`.** AI menemukan dekorator `@authentication_classes([SessionAuthentication])` pada view Awards yang akan membuat token Flutter selalu `401`. Ini salah satu alasan memilih Education dengan endpoint baru.
- **Test backend gagal di percobaan pertama**: `ListField(child=CharField())` menolak course kosong `"  "` (400), dan urutan list bergeser karena data migration sudah mengisi Education. Keduanya diperbaiki (`allow_blank=True` lalu disaring, dan test mencari entri berdasarkan `id`).
- **`pumpAndSettle` timeout** di widget test karena spinner tombol *Save* masih berputar saat dialog sukses terbuka. Penyebabnya, dialog di-`await` di dalam blok `try` sebelum `finally` mematikan spinner. Kode diubah agar spinner dimatikan dulu, lalu dialog ditampilkan.
- **Klaim "berhasil" yang keliru.** Saat mencoba `flutter build apk` secara lokal, perintah tampak sukses (exit code 0) padahal hanya exit code dari `tail` di pipe. Output aslinya `No Android SDK found`. APK rilis hanya bisa dibangun oleh job `build_apk` di CI, jadi output perintah harus dibaca, bukan hanya exit code-nya.
- **CI tidak bisa dibuktikan hijau oleh AI.** Run GitHub Actions gagal sebelum job dimulai dengan pesan *"The job was not started because your account is locked due to a billing issue"*, jadi ini masalah akun, bukan kode. Langkah yang dijalankan job `build` (`build_runner`, `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test`) sudah diverifikasi lulus secara lokal. Status hijau dan artifact APK di GitHub tetap perlu saya pastikan setelah masalah billing diselesaikan.
- **Uji end-to-end tetap manual.** Test memakai `MockClient`, bukan server asli, jadi alur login, POST, cek di web Django, dan hapus token di Admin untuk menguji `401` tetap saya jalankan sendiri di emulator atau Chrome.
