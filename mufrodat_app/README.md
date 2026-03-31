# Mufrodatku - Islamic Arabic Learning App

🕌 **Mufrodatku** adalah aplikasi Flutter pembelajaran kosakata Arab (mufrodat) yang dirancang untuk membantu pengguna belajar dan menghafal kosakata Arab dengan cara yang interaktif dan menyenangkan.

## ✨ Fitur Utama

### 📚 Kamus Arab-Indonesia-Inggris
- Database kosakata Arab yang lengkap dengan terjemahan Indonesia dan Inggris
- Filter berdasarkan kategori (Benda, Hewan, dll)
- Pencarian kosakata dengan mudah
- Level kesulitan (Easy, Medium, Hard)

### 🎯 Quiz Interaktif
- Quiz matching untuk melatih pemahaman kosakata
- Sistem skor dan combo
- Timer untuk menambah tantangan
- Tracking progress belajar

### 🔖 Bookmark & Favorites
- Simpan kosakata favorit untuk dipelajari kembali
- Quick access ke kata-kata yang sulit
- Personalized learning experience

### 📊 Progress Tracking
- Sistem level dan XP
- Streak harian untuk memotivasi belajar
- Statistik pembelajaran
- Achievement badges

### 🔔 Notifikasi
- Notifikasi pembelajaran kosakata baru
- Pengingat belajar harian
- Achievement notifications

### 🎨 UI/UX
- Material Design 3
- Dark mode support
- Responsive design (mobile & tablet)
- Animasi yang smooth
- Tema hijau Islamic yang menenangkan

### 🔊 Text-to-Speech
- Pengucapan kosakata Arab dengan audio
- Multiple voice support

### 💾 Export Data
- Export progress pembelajaran
- Backup data

## 🏗️ Arsitektur

Aplikasi ini menggunakan **Provider** untuk state management dengan struktur folder yang terorganisir:

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/                   # Data models
│   ├── word.dart            # Model kosakata
│   ├── user_progress.dart   # Model progress user
│   └── tutorial_item.dart   # Model tutorial
├── providers/                # State management
│   ├── kamus_provider.dart  # State management kamus
│   ├── progress_provider.dart # State management progress
│   ├── quiz_provider.dart   # State management quiz
│   ├── theme_provider.dart  # State management tema
│   └── voice_provider.dart  # State management voice/TTS
├── screens/                  # UI Pages
│   ├── dashboard/           # Dashboard pages
│   ├── quiz/                # Quiz pages
│   ├── bookmark/            # Bookmark pages
│   ├── settings/            # Settings pages
│   ├── home_page.dart
│   ├── kamus_page.dart
│   ├── detail_page.dart
│   └── ...
├── widgets/                  # Reusable widgets
│   ├── word_card.dart
│   └── word_list_item.dart
└── services/                 # Business logic services
    └── notification_service.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>= 3.11.0)
- Dart SDK (>= 3.11.0)
- Android Studio / VS Code
- Emulator atau device fisik

### Installation

1. **Clone repository**
   ```bash
   git clone <repository-url>
   cd mufrodat_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (jika diperlukan)**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run aplikasi**
   ```bash
   flutter run
   ```

## 📦 Dependencies Utama

| Package | Versi | Deskripsi |
|---------|-------|-----------|
| `provider` | ^6.1.1 | State management |
| `shared_preferences` | ^2.2.2 | Local storage |
| `flutter_tts` | ^3.8.3 | Text-to-speech |
| `flutter_local_notifications` | ^17.0.0 | Local notifications |
| `path_provider` | ^2.1.2 | Path provider |
| `url_launcher` | ^6.2.4 | URL launcher |
| `json_annotation` | ^4.8.1 | JSON serialization |

## 🛠️ Development

### Running Tests
```bash
flutter test
```

### Building APK
```bash
flutter build apk --release
```

### Building for Web
```bash
flutter build web
```

## 🎨 Customization

### Mengubah Tema
Edit `ThemeProvider` di `lib/providers/theme_provider.dart`

### Menambah Kosakata Baru
Edit file `assets/data/kamus.json`

### Mengubah Notifikasi
Edit `NotificationService` di `lib/services/notification_service.dart`

## 📱 Screenshots

<!-- Tambahkan screenshots aplikasi di sini -->

## 🤝 Contributing

Kontribusi sangat diapresiasi! Silakan:
1. Fork repository ini
2. Buat feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit perubahan (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buka Pull Request

## 📄 License

Project ini dilisensikan di bawah [MIT License](LICENSE).

## 👨‍💻 Developer

**azmadev**

## 🙏 Acknowledgments

- Flutter team untuk framework yang luar biasa
- Provider package untuk state management
- Semua kontributor open source

## 📞 Support

Jika ada pertanyaan atau masalah, silakan buka issue di repository ini.

---

**Happy Learning! 🎓✨**
