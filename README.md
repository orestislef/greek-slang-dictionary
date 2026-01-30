# Greek Slang Dictionary App

A modern, fast, and user-friendly Flutter application for browsing Greek slang terms and expressions. Built with performance and beautiful UI in mind.

## Features

- **🔍 Smart Search**: Real-time search with suggestions and history
- **📚 24,000+ Entries**: Extensive Greek slang dictionary database
- **💾 Memory Efficient**: SQLite database with lazy loading - handles 24,000+ items smoothly
- **⭐ Favorites**: Save your favorite slang terms for quick access
- **🎨 Modern UI**: 
  - Glassmorphism blur effects on app bar
  - Smooth Hero animations between screens
  - Shimmer loading skeletons for better UX
  - Material 3 design
- **⚡ Fast**: Indexed database queries for instant search results
- **🌐 External Links**: Direct links to slang.gr for detailed definitions

## Screenshots

*Add your screenshots here*

## Technical Highlights

### Architecture
- **SQLite Database**: Stores all 24,000+ lemmas locally with proper indexing
- **Repository Pattern**: Clean separation of data layer
- **Lazy Loading**: Only loads visible items (20 at a time) for memory efficiency
- **Search Indexing**: Normalized Greek text for fast queries

### Performance Optimizations
- Database pagination with OFFSET/LIMIT
- Greek character normalization (ά→α, έ→ε, etc.)
- Cached favorites status
- Shimmer skeleton loaders instead of spinners

### UI/UX
- **Hero Animations**: Smooth title transitions from list to detail
- **Glassmorphism AppBar**: Blur effect with gradient overlay
- **Infinite Scroll**: Automatically loads more items as you scroll
- **Search Suggestions**: Auto-complete based on database content
- **Search History**: Recent searches with one-tap access

## Getting Started

### Prerequisites
- Flutter SDK 3.6.0 or higher
- Dart 3.6.0 or higher
- Android Studio / VS Code with Flutter extension

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/greek-slang-dictionary.git
cd greek-slang-dictionary
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── lemma.dart              # Data model for slang terms
├── screens/
│   ├── home_screen.dart        # Main search screen
│   ├── lemma_detail_screen.dart # Detail view with definition
│   └── favorites_screen.dart    # Saved favorites
├── services/
│   ├── database_service.dart   # SQLite database operations
│   ├── lemma_service.dart      # Business logic for lemmas
│   └── storage_service.dart    # Favorites and history storage
└── widgets/
    ├── lemma_card.dart         # List item widget
    ├── search_bar_with_suggestions.dart  # Search with autocomplete
    ├── skeleton_loading.dart    # Shimmer loading effect
    └── gradient_blur.dart       # Glassmorphism effect
```

## Dependencies

- `sqflite: ^2.3.0` - SQLite database for local storage
- `shimmer: ^3.0.0` - Loading skeleton animations
- `url_launcher: ^6.3.2` - Open external links
- `path_provider: ^2.1.5` - Access device storage
- `path: ^1.9.0` - File path utilities

## Data Source

The app uses a local JSON file (`assets/lemmas.json`) containing Greek slang terms imported from slang.gr. The data is automatically imported into SQLite on first launch for optimal performance.

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is open source. Feel free to use, modify, and distribute.

## Acknowledgments

- Data sourced from [slang.gr](https://www.slang.gr)
- Built with Flutter and ❤️

---

**Made for learning Greek slang the easy way!** 🇬🇷
