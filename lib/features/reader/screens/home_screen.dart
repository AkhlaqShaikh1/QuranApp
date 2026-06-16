import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/services/quran_data_service.dart';
import '../providers/reader_provider.dart';
import '../../bookmarks/screens/bookmarks_screen.dart';
import '../../dua/screens/dua_categories_screen.dart';
import '../../pdf_library/screens/pdf_library_screen.dart';
import '../../search/screens/search_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../tasbeeh/screens/tasbeeh_screen.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('15-Line Quran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _openSearch(context),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _HomeTab(),
          _SurahListTab(),
          _JuzListTab(),
          const BookmarksScreen(),
          const PdfLibraryScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Surah',
          ),
          NavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers),
            label: 'Juz',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Bookmarks',
          ),
          NavigationDestination(
            icon: Icon(Icons.picture_as_pdf_outlined),
            selectedIcon: Icon(Icons.picture_as_pdf),
            label: 'Library',
          ),
        ],
      ),
    );
  }

  Future<void> _openSearch(BuildContext context) async {
    final page = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
    if (page != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ReaderScreen(initialPage: page, trackProgress: false)),
      );
    }
  }
}

class _HomeTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final reader = context.watch<ReaderProvider>();
    final quranData = context.read<QuranDataService>();
    final lastPage = reader.currentPage;
    final surah = quranData.getSurahForPage(lastPage);
    final juz = quranData.getJuzForPage(lastPage);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ContinueReadingCard(
            lastPage: lastPage,
            surahName: surah?.nameEn ?? '',
            surahNameAr: surah?.nameAr ?? '',
            juzNumber: juz?.id ?? 1,
            isDark: isDark,
            theme: theme,
          ),
          const SizedBox(height: 24),
          _QuickAccessSection(theme: theme, lastPage: lastPage),
          const SizedBox(height: 24),
          _ToolsSection(theme: theme),
          const SizedBox(height: 24),
          _StatsSection(
            lastPage: lastPage,
            khatmCount: reader.khatmCount,
            theme: theme,
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingCard extends StatelessWidget {
  final int lastPage;
  final String surahName;
  final String surahNameAr;
  final int juzNumber;
  final bool isDark;
  final ThemeData theme;

  const _ContinueReadingCard({
    required this.lastPage,
    required this.surahName,
    required this.surahNameAr,
    required this.juzNumber,
    required this.isDark,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ReaderScreen(initialPage: lastPage),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1B5E20), const Color(0xFF0D3311)]
                : [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1B5E20).withAlpha(60),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Continue Reading',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.play_circle_fill,
                  color: Color(0xFFD4A843),
                  size: 36,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (surahNameAr.isNotEmpty)
              Text(
                surahNameAr,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textDirection: TextDirection.rtl,
              ),
            const SizedBox(height: 4),
            Text(
              surahName,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(label: 'Page $lastPage'),
                const SizedBox(width: 8),
                _InfoChip(label: 'Juz $juzNumber'),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: lastPage / 610,
                backgroundColor: Colors.white.withAlpha(30),
                valueColor: const AlwaysStoppedAnimation(Color(0xFFD4A843)),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${((lastPage / 610) * 100).toStringAsFixed(1)}% completed',
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withAlpha(30)),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}

class _QuickAccessSection extends StatelessWidget {
  final ThemeData theme;
  final int lastPage;

  const _QuickAccessSection({required this.theme, required this.lastPage});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Access',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.bookmark_outlined,
                label: 'Last Read\nPage $lastPage',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderScreen(initialPage: lastPage),
                  ),
                ),
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.first_page,
                label: 'First Page',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReaderScreen(initialPage: 1, trackProgress: false),
                  ),
                ),
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.star_outline,
                label: 'Ya-Sin',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReaderScreen(initialPage: 440, trackProgress: false),
                  ),
                ),
                theme: theme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.auto_awesome,
                label: 'Al-Mulk',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReaderScreen(initialPage: 562, trackProgress: false),
                  ),
                ),
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.favorite_outline,
                label: 'Ar-Rahman',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReaderScreen(initialPage: 531, trackProgress: false),
                  ),
                ),
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickAccessCard(
                icon: Icons.wb_sunny_outlined,
                label: 'Al-Waqiah',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReaderScreen(initialPage: 534, trackProgress: false),
                  ),
                ),
                theme: theme,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final ThemeData theme;

  const _QuickAccessCard({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolsSection extends StatelessWidget {
  final ThemeData theme;

  const _ToolsSection({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tools',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ToolCard(
                icon: Icons.menu_book,
                label: 'Duas &\nAdhkar',
                color: const Color(0xFF1B5E20),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DuaCategoriesScreen()),
                ),
                theme: theme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ToolCard(
                icon: Icons.touch_app,
                label: 'Tasbeeh\nCounter',
                color: const Color(0xFFD4A843),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TasbeehScreen()),
                ),
                theme: theme,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final ThemeData theme;

  const _ToolCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, color.withAlpha(180)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(40),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final int lastPage;
  final int khatmCount;
  final ThemeData theme;

  const _StatsSection({
    required this.lastPage,
    required this.khatmCount,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Reading Progress',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  value: '$lastPage',
                  label: 'Current Page',
                  theme: theme,
                ),
                Container(height: 40, width: 1, color: theme.dividerColor),
                _StatItem(
                  value: '${((lastPage / 610) * 100).toStringAsFixed(0)}%',
                  label: 'Complete',
                  theme: theme,
                ),
                Container(height: 40, width: 1, color: theme.dividerColor),
                _StatItem(
                  value: '$khatmCount',
                  label: 'Khatm',
                  theme: theme,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final ThemeData theme;

  const _StatItem({
    required this.value,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _SurahListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final quranData = context.read<QuranDataService>();

    return ListView.builder(
      itemCount: quranData.surahs.length,
      itemBuilder: (context, index) {
        final surah = quranData.surahs[index];
        final theme = Theme.of(context);

        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${surah.id}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                fontSize: 13,
              ),
            ),
          ),
          title: Text(
            surah.nameEn,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '${surah.revelationType == "meccan" ? "Meccan" : "Medinan"} - ${surah.verses} verses',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          trailing: Text(
            surah.nameAr,
            style: const TextStyle(fontSize: 20),
            textDirection: TextDirection.rtl,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReaderScreen(initialPage: surah.startPage, trackProgress: false),
              ),
            );
          },
        );
      },
    );
  }
}

class _JuzListTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final quranData = context.read<QuranDataService>();

    return ListView.builder(
      itemCount: quranData.juzList.length,
      itemBuilder: (context, index) {
        final juz = quranData.juzList[index];
        final theme = Theme.of(context);

        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${juz.id}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          title: Text(
            'Juz ${juz.id}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            'Starts at page ${juz.startPage}',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
          trailing: Text(
            juz.nameAr,
            style: const TextStyle(fontSize: 18),
            textDirection: TextDirection.rtl,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ReaderScreen(initialPage: juz.startPage, trackProgress: false),
              ),
            );
          },
        );
      },
    );
  }
}
