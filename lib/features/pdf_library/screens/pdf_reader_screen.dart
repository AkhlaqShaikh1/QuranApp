import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';
import '../providers/pdf_provider.dart';
import '../../../shared/models/pdf_book.dart';

class PdfReaderScreen extends StatefulWidget {
  final PdfBook book;

  const PdfReaderScreen({super.key, required this.book});

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  late final PdfViewerController _controller;
  bool _showOverlay = true;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.book.lastReadPage;
    _controller = PdfViewerController();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _saveProgress() {
    context.read<PdfProvider>().updateLastReadPage(widget.book.id, _currentPage);
  }

  void _goToPage(int page) {
    if (page >= 1 && page <= widget.book.totalPages) {
      _controller.goToPage(pageNumber: page);
    }
  }

  void _showGoToPageDialog() {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Go to Page'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter page number (1-${widget.book.totalPages})',
            border: const OutlineInputBorder(),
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
              final page = int.tryParse(textController.text);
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => setState(() => _showOverlay = !_showOverlay),
            child: PdfViewer.file(
              widget.book.filePath,
              controller: _controller,
              params: PdfViewerParams(
                onPageChanged: (pageNumber) {
                  if (pageNumber != null) {
                    setState(() => _currentPage = pageNumber);
                    _saveProgress();
                  }
                },
              ),
              initialPageNumber: widget.book.lastReadPage,
            ),
          ),
          if (_showOverlay) ...[
            _buildTopBar(isDark),
            _buildBottomBar(isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isDark) {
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
                  child: Text(
                    widget.book.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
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
                  '$_currentPage',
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
                    child: Slider(
                      value: _currentPage.toDouble().clamp(1, widget.book.totalPages.toDouble()),
                      min: 1,
                      max: widget.book.totalPages.toDouble(),
                      onChanged: (value) => _goToPage(value.round()),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${widget.book.totalPages}',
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
