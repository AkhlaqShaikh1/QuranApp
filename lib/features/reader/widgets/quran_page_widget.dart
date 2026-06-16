import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

class QuranPageWidget extends StatelessWidget {
  final int pageNumber;

  const QuranPageWidget({super.key, required this.pageNumber});

  String get _assetPath {
    final paddedNumber = pageNumber.toString().padLeft(3, '0');
    return 'assets/quran_pages/page$paddedNumber.webp';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PhotoView(
      imageProvider: AssetImage(_assetPath),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 3.0,
      initialScale: PhotoViewComputedScale.contained,
      backgroundDecoration: BoxDecoration(
        color: isDark ? const Color(0xFF121212) : const Color(0xFFF5F0E8),
      ),
      loadingBuilder: (context, event) => Center(
        child: _PlaceholderPage(pageNumber: pageNumber, isDark: isDark),
      ),
      errorBuilder: (context, error, stackTrace) => Center(
        child: _PlaceholderPage(pageNumber: pageNumber, isDark: isDark),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  final int pageNumber;
  final bool isDark;

  const _PlaceholderPage({required this.pageNumber, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : const Color(0xFFD4A843),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 60 : 25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.menu_book_rounded,
            size: 64,
            color: isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20),
          ),
          const SizedBox(height: 16),
          Text(
            'Page $pageNumber',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : const Color(0xFF1B5E20),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'صفحہ $pageNumber',
            style: TextStyle(
              fontSize: 20,
              color: isDark ? Colors.white54 : Colors.grey.shade600,
            ),
            textDirection: TextDirection.rtl,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF81C784) : const Color(0xFF1B5E20)).withAlpha(25),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Add Quran page images to\nassets/quran_pages/',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
