import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../shared/services/quran_data_service.dart';
import '../../../shared/models/surah.dart';
import '../../../shared/models/juz.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  List<Surah> _filteredSurahs = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final quranData = context.read<QuranDataService>();
    _filteredSurahs = quranData.surahs;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final quranData = context.read<QuranDataService>();
    setState(() {
      if (query.isEmpty) {
        _filteredSurahs = quranData.surahs;
      } else {
        _filteredSurahs = quranData.searchSurahs(query);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final quranData = context.read<QuranDataService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: const Color(0xFFD4A843),
          tabs: const [
            Tab(text: 'Surah'),
            Tab(text: 'Juz'),
            Tab(text: 'Page'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSurahTab(theme),
          _buildJuzTab(quranData, theme),
          _buildPageTab(theme),
        ],
      ),
    );
  }

  Widget _buildSurahTab(ThemeData theme) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: 'Search surah name...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: theme.cardTheme.color,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filteredSurahs.length,
            itemBuilder: (context, index) {
              final surah = _filteredSurahs[index];
              return _SurahTile(
                surah: surah,
                onTap: () => Navigator.pop(context, surah.startPage),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJuzTab(QuranDataService quranData, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: quranData.juzList.length,
      itemBuilder: (context, index) {
        final juz = quranData.juzList[index];
        return _JuzTile(
          juz: juz,
          onTap: () => Navigator.pop(context, juz.startPage),
        );
      },
    );
  }

  Widget _buildPageTab(ThemeData theme) {
    final controller = TextEditingController();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.find_in_page_outlined,
            size: 64,
            color: theme.colorScheme.primary.withAlpha(100),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24),
            decoration: InputDecoration(
              hintText: 'Page number',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onSubmitted: (value) {
              final page = int.tryParse(value);
              if (page != null && page >= 1 && page <= 610) {
                Navigator.pop(context, page);
              }
            },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              final page = int.tryParse(controller.text);
              if (page != null && page >= 1 && page <= 610) {
                Navigator.pop(context, page);
              }
            },
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Go to Page'),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter a page between 1 and 610',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;

  const _SurahTile({required this.surah, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E20).withAlpha(20),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          '${surah.id}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
      title: Text(surah.nameEn, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${surah.nameTranslation} - ${surah.verses} verses',
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
      ),
      trailing: Text(
        surah.nameAr,
        style: const TextStyle(fontSize: 18),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}

class _JuzTile extends StatelessWidget {
  final Juz juz;
  final VoidCallback onTap;

  const _JuzTile({required this.juz, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF1B5E20).withAlpha(20),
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
      title: Text('Juz ${juz.id}', style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('Page ${juz.startPage}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      trailing: Text(
        juz.nameAr,
        style: const TextStyle(fontSize: 18),
        textDirection: TextDirection.rtl,
      ),
    );
  }
}
