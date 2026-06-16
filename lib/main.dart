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
import 'features/pdf_library/providers/pdf_provider.dart';
import 'features/tasbeeh/providers/tasbeeh_provider.dart';
import 'features/reader/providers/reader_provider.dart';
import 'features/reader/screens/splash_screen.dart';
import 'shared/services/dua_service.dart';
import 'shared/services/location_dua_service.dart';
import 'package:home_widget/home_widget.dart';

Future<void> _initWidgets(
  TasbeehProvider tasbeehProvider,
  LocationDuaService locationDuaService,
) async {
  if (tasbeehProvider.tasbeehs.isNotEmpty) {
    final first = tasbeehProvider.tasbeehs.first;
    await HomeWidget.saveWidgetData('tasbeeh_name', first.name);
    await HomeWidget.saveWidgetData('tasbeeh_arabic', first.arabic ?? '');
    await HomeWidget.saveWidgetData('tasbeeh_count', first.count);
    await HomeWidget.saveWidgetData('tasbeeh_target', first.target);
    await HomeWidget.updateWidget(androidName: 'TasbeehWidgetProvider');
  }
  await locationDuaService.updateWidgetData();
}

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
  final pdfProvider = PdfProvider(databaseService);
  await pdfProvider.loadBooks();
  final duaService = DuaService();
  await duaService.initialize();
  final tasbeehProvider = TasbeehProvider(databaseService);
  await tasbeehProvider.loadTasbeehs();

  final locationDuaService = LocationDuaService(duaService);
  _initWidgets(tasbeehProvider, locationDuaService);

  runApp(
    QuranApp(
      prefs: prefs,
      quranDataService: quranDataService,
      readingProgressService: readingProgressService,
      bookmarkProvider: bookmarkProvider,
      pdfProvider: pdfProvider,
      duaService: duaService,
      tasbeehProvider: tasbeehProvider,
    ),
  );
}

class QuranApp extends StatelessWidget {
  final SharedPreferences prefs;
  final QuranDataService quranDataService;
  final ReadingProgressService readingProgressService;
  final BookmarkProvider bookmarkProvider;
  final PdfProvider pdfProvider;
  final DuaService duaService;
  final TasbeehProvider tasbeehProvider;

  const QuranApp({
    super.key,
    required this.prefs,
    required this.quranDataService,
    required this.readingProgressService,
    required this.bookmarkProvider,
    required this.pdfProvider,
    required this.duaService,
    required this.tasbeehProvider,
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
        ChangeNotifierProvider.value(value: pdfProvider),
        Provider<DuaService>.value(value: duaService),
        ChangeNotifierProvider.value(value: tasbeehProvider),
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
