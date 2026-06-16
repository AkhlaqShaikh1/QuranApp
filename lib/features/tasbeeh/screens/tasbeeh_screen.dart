import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/tasbeeh_provider.dart';
import '../../../shared/models/tasbeeh.dart';

class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbeeh Counter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: Consumer<TasbeehProvider>(
        builder: (context, provider, _) {
          if (provider.tasbeehs.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.tasbeehs.length,
            itemBuilder: (context, index) {
              return _TasbeehCard(
                tasbeeh: provider.tasbeehs[index],
                theme: theme,
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameController = TextEditingController();
    final arabicController = TextEditingController();
    final targetController = TextEditingController(text: '33');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Counter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. SubhanAllah',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: arabicController,
              decoration: const InputDecoration(
                labelText: 'Arabic (optional)',
                hintText: 'سُبْحَانَ اللَّهِ',
                border: OutlineInputBorder(),
              ),
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Target count',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                final arabic = arabicController.text.trim();
                final target = int.tryParse(targetController.text) ?? 33;
                context.read<TasbeehProvider>().addTasbeeh(
                  name,
                  arabic: arabic.isEmpty ? null : arabic,
                  target: target,
                );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _TasbeehCard extends StatelessWidget {
  final Tasbeeh tasbeeh;
  final ThemeData theme;

  const _TasbeehCard({required this.tasbeeh, required this.theme});

  @override
  Widget build(BuildContext context) {
    final progress = tasbeeh.target > 0
        ? (tasbeeh.count / tasbeeh.target).clamp(0.0, 1.0)
        : 0.0;
    final isComplete = tasbeeh.count >= tasbeeh.target;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          HapticFeedback.lightImpact();
          context.read<TasbeehProvider>().increment(tasbeeh.id);
          if (tasbeeh.count + 1 == tasbeeh.target) {
            HapticFeedback.heavyImpact();
          }
        },
        onLongPress: () => _showOptions(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              if (tasbeeh.arabic != null) ...[
                Text(
                  tasbeeh.arabic!,
                  style: const TextStyle(fontSize: 22),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 4),
              ],
              Text(
                tasbeeh.name,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${tasbeeh.count}',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: isComplete ? const Color(0xFF1B5E20) : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'of ${tasbeeh.target}',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: theme.colorScheme.primary.withAlpha(20),
                  valueColor: AlwaysStoppedAnimation(
                    isComplete ? const Color(0xFF1B5E20) : const Color(0xFFD4A843),
                  ),
                  minHeight: 4,
                ),
              ),
              if (isComplete) ...[
                const SizedBox(height: 8),
                const Text(
                  'Target reached!',
                  style: TextStyle(
                    color: Color(0xFF1B5E20),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Reset Count'),
              onTap: () {
                Navigator.pop(ctx);
                context.read<TasbeehProvider>().resetCount(tasbeeh.id);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                context.read<TasbeehProvider>().deleteTasbeeh(tasbeeh.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
