import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdfx/pdfx.dart';

import '../../cubit/library/library_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../widgets/state_views.dart';

/// Читалка PDF. Открывается на последней странице и сохраняет прогресс чтения при выходе.
class PdfReaderScreen extends StatefulWidget {
  const PdfReaderScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  late final LibraryCubit _cubit = context.read<LibraryCubit>();
  PdfControllerPinch? _controller;
  Book? _book;
  int _page = 1;
  int _total = 0;
  int _startPage = 1;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    final book = _cubit.byId(widget.bookId);
    _book = book;
    final path = book?.pdfPath;
    if (book == null || path == null || !File(path).existsSync()) {
      _missing = true;
      return;
    }
    _startPage = book.currentPage > 0 ? book.currentPage : 1;
    _page = _startPage;
    _total = book.totalPages;
    _controller = PdfControllerPinch(document: PdfDocument.openFile(path), initialPage: _startPage);
  }

  @override
  void dispose() {
    _saveProgress();
    _controller?.dispose();
    super.dispose();
  }

  /// Сохраняет страницу в книге (и число страниц, если оно не было задано).
  void _saveProgress() {
    final book = _book;
    if (book == null || _missing || _page == _startPage) return;
    var updated = book;
    if (book.totalPages == 0 && _total > 0) updated = updated.copyWith(totalPages: _total);
    _cubit.updateBook(updated.withProgress(_page));
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Scaffold(
      appBar: AppBar(
        title: Text(_book?.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (_total > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(context.tr('reader_page', args: {'page': '$_page', 'total': '$_total'})),
              ),
            ),
        ],
      ),
      body: controller == null
          ? const EmptyView(icon: Icons.picture_as_pdf, titleKey: 'pdf_missing')
          : PdfViewPinch(
              controller: controller,
              onDocumentLoaded: (doc) => setState(() => _total = doc.pagesCount),
              onPageChanged: (page) => setState(() => _page = page),
              onDocumentError: (_) => showSnack(context, 'pdf_error', error: true),
            ),
    );
  }
}
