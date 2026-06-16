import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/reader_provider.dart';
import '../../bookmarks/providers/bookmark_provider.dart';
import '../../../shared/services/quran_data_service.dart';
import '../widgets/quran_page_widget.dart';
import '../../search/screens/search_screen.dart';

class ReaderScreen extends StatefulWidget {
  final int? initialPage;
  final bool trackProgress;

  const ReaderScreen({super.key, this.initialPage, this.trackProgress = true});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late PageController _pageController;

  int _localPage = 1;

  @override
  void initState() {
    super.initState();
    final reader = context.read<ReaderProvider>();
    final startPage = widget.initialPage ?? reader.currentPage;
    _localPage = startPage;
    if (widget.trackProgress && widget.initialPage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        reader.setPage(startPage);
      });
    }
    _pageController = PageController(initialPage: startPage - 1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= 610) {
      _pageController.jumpToPage(page - 1);
      _localPage = page;
      if (widget.trackProgress) {
        context.read<ReaderProvider>().setPage(page);
      } else {
        setState(() {});
      }
    }
  }

  void _showGoToPageDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Go to Page'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter page number (1-610)',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            final page = int.tryParse(value);
            if (page != null) {
              Navigator.pop(ctx);
              _goToPage(page);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final page = int.tryParse(controller.text);
              if (page != null) {
                Navigator.pop(ctx);
                _goToPage(page);
              }
            },
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }

  void _showKhatmDialog(ReaderProvider reader) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Khatm Mubarak!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 64, color: Color(0xFFD4A843)),
            const SizedBox(height: 16),
            Text(
              'You have completed the Quran!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 8),
            Text(
              'Total completions: ${reader.khatmCount}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Alhamdulillah'),
          ),
        ],
      ),
    );
    reader.clearKhatmFlag();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ReaderProvider>(
        builder: (context, reader, child) {
          if (widget.trackProgress && reader.justCompletedKhatm) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showKhatmDialog(reader);
            });
          }
          final displayPage = widget.trackProgress ? reader.currentPage : _localPage;
          return Stack(
            children: [
              GestureDetector(
                onTap: () => reader.toggleOverlay(),
                child: PageView.builder(
                  controller: _pageController,
                  reverse: true,
                  itemCount: reader.totalPages,
                  onPageChanged: (index) {
                    _localPage = index + 1;
                    if (widget.trackProgress) {
                      reader.setPage(index + 1);
                    } else {
                      setState(() {});
                    }
                  },
                  itemBuilder: (context, index) {
                    return QuranPageWidget(pageNumber: index + 1);
                  },
                ),
              ),
              if (reader.showOverlay) ...[
                _buildTopBar(reader, displayPage),
                _buildBottomBar(reader, displayPage),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopBar(ReaderProvider reader, int displayPage) {
    final quranData = context.read<QuranDataService>();
    final surah = quranData.getSurahForPage(displayPage);
    final juz = quranData.getJuzForPage(displayPage);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              (isDark ? Colors.black : const Color(0xFF1B5E20)).withAlpha(220),
              (isDark ? Colors.black : const Color(0xFF1B5E20)).withAlpha(0),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (surah != null)
                        Text(
                          surah.nameAr,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      if (juz != null)
                        Text(
                          'Juz ${juz.id} - ${surah?.nameEn ?? ""}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Consumer<BookmarkProvider>(
                  builder: (context, bookmarkProvider, _) {
                    final isBookmarked = bookmarkProvider.isPageBookmarked(displayPage);
                    return IconButton(
                      icon: Icon(
                        isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                        color: isBookmarked ? const Color(0xFFD4A843) : Colors.white,
                      ),
                      onPressed: () {
                        bookmarkProvider.toggleBookmark(
                          displayPage,
                          surahName: surah?.nameEn,
                        );
                      },
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white),
                  onPressed: () async {
                    final page = await Navigator.push<int>(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                    if (page != null) _goToPage(page);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ReaderProvider reader, int displayPage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              (isDark ? Colors.black : const Color(0xFF1B5E20)).withAlpha(220),
              (isDark ? Colors.black : const Color(0xFF1B5E20)).withAlpha(0),
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '$displayPage',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: const Color(0xFFD4A843),
                      inactiveTrackColor: Colors.white24,
                      thumbColor: const Color(0xFFD4A843),
                      overlayColor: const Color(0xFFD4A843).withAlpha(40),
                      trackHeight: 3,
                    ),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Slider(
                        value: displayPage.toDouble(),
                        min: 1,
                        max: reader.totalPages.toDouble(),
                        onChanged: (value) => _goToPage(value.round()),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${reader.totalPages}',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.pin_drop_outlined, color: Colors.white, size: 20),
                  onPressed: _showGoToPageDialog,
                  tooltip: 'Go to page',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
