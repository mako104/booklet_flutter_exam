import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/library/library_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../auth/auth_widgets.dart' show translateError;

/// Создание и редактирование книги (Create / Update).
class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.book});

  /// null — создание новой книги.
  final Book? book;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(text: widget.book?.title ?? '');
  late final TextEditingController _author = TextEditingController(text: widget.book?.author ?? '');
  late final TextEditingController _description = TextEditingController(text: widget.book?.description ?? '');
  late final TextEditingController _pages =
      TextEditingController(text: (widget.book?.totalPages ?? 0) > 0 ? '${widget.book!.totalPages}' : '');
  late BookTag _tag = widget.book?.tag ?? BookTag.hobby;

  bool get _isEdit => widget.book != null;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _description.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.read<LibraryCubit>();
    final pages = int.tryParse(_pages.text.trim()) ?? 0;
    final old = widget.book;
    if (old == null) {
      cubit.addBook(Book(
        title: _title.text.trim(),
        author: _author.text.trim(),
        description: _description.text.trim(),
        tag: _tag,
        totalPages: pages,
        addedAt: DateTime.now(),
      ));
    } else {
      final updated = old.copyWith(
        title: _title.text.trim(),
        author: _author.text.trim(),
        description: _description.text.trim(),
        tag: _tag,
        totalPages: pages,
      );
      // при изменении числа страниц пересчитываем прогресс и статус
      cubit.updateBook(pages > 0 && pages != old.totalPages ? updated.withProgress(old.currentPage) : updated);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(_isEdit ? 'edit_book' : 'add_book'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _title,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: context.tr('book_title')),
                  validator: (v) => translateError(context, Validators.required(v)),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _author,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: context.tr('book_author')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _description,
                  minLines: 3,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: context.tr('book_description')),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pages,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: context.tr('book_pages')),
                  validator: (v) => translateError(context, Validators.integer(v, min: 0, max: 20000, allowEmpty: true)),
                ),
                const SizedBox(height: 16),
                Text(context.tr('book_tag'), style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in BookTag.values)
                      ChoiceChip(
                        label: Text(context.tr('tag_${t.name}')),
                        selected: _tag == t,
                        onSelected: (_) => setState(() => _tag = t),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: Text(context.tr('save')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
