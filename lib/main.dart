import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/app_theme.dart';
import 'shared/services/database_service.dart';
import 'shared/services/quran_data_service.dart';
import 'shared/services/reading_progress_service.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/bookmarks/providers/bookmark_provider.dart';
import 'features/reader/providers/reader_provider.dart';
import 'features/reader/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final prefs = await SharedPreferences.getInstance();
  final databaseService = DatabaseService();
  final quranDataService = QuranDataService();
  await quranDataService.initialize();

  final readingProgressService = ReadingProgressService(prefs);
  final bookmarkProvider = BookmarkProvider(databaseService);
  await bookmarkProvider.loadBookmarks();

  runApp(
    QuranApp(
      prefs: prefs,
      quranDataService: quranDataService,
      readingProgressService: readingProgressService,
      bookmarkProvider: bookmarkProvider,
    ),
  );
}

class QuranApp extends StatelessWidget {
  final SharedPreferences prefs;
  final QuranDataService quranDataService;
  final ReadingProgressService readingProgressService;
  final BookmarkProvider bookmarkProvider;

  const QuranApp({
    super.key,
    required this.prefs,
    required this.quranDataService,
    required this.readingProgressService,
    required this.bookmarkProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<QuranDataService>.value(value: quranDataService),
        Provider<ReadingProgressService>.value(value: readingProgressService),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(prefs),
        ),
        ChangeNotifierProvider.value(value: bookmarkProvider),
        ChangeNotifierProvider(
          create: (_) => ReaderProvider(readingProgressService, quranDataService),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: '15-Line Quran',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
