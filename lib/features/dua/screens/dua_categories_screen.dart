import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/dua.dart';
import '../../../shared/services/dua_service.dart';
import 'dua_list_screen.dart';

class DuaCategoriesScreen extends StatelessWidget {
  const DuaCategoriesScreen({super.key});

  static const _iconMap = <String, IconData>{
    'mosque': Icons.mosque,
    'refresh': Icons.refresh,
    'directions_walk': Icons.directions_walk,
    'door_front': Icons.door_front_door,
    'wb_sunny': Icons.wb_sunny,
    'nightlight': Icons.nightlight_round,
    'self_improvement': Icons.self_improvement,
    'favorite': Icons.favorite,
  };

  @override
  Widget build(BuildContext context) {
    final duaService = context.read<DuaService>();
    final categories = duaService.categories;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Duas & Adhkar')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return _CategoryCard(
            category: category,
            icon: _iconMap[category.icon] ?? Icons.menu_book,
            theme: theme,
          );
        },
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final DuaCategory category;
  final IconData icon;
  final ThemeData theme;

  const _CategoryCard({
    required this.category,
    required this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isUmrah = category.id.startsWith('umrah_') || category.id == 'masjid';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DuaListScreen(category: category),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (isUmrah ? const Color(0xFF1B5E20) : theme.colorScheme.primary).withAlpha(20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isUmrah ? const Color(0xFF1B5E20) : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${category.duas.length} duas',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              if (isUmrah)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E20).withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Umrah',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
        ),
      ),
    );
  }
}
