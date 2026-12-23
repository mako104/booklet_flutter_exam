import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/validators.dart';
import '../../cubit/profile/profile_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/state_views.dart';
import '../auth/auth_widgets.dart' show translateError;

/// Редактирование профиля: никнейм, о себе, любимый жанр.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nickname;
  late final TextEditingController _bio;
  late final TextEditingController _genre;
  late final String _email;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileCubit>().state.user;
    _email = user?.email ?? '';
    _nickname = TextEditingController(text: user?.nickname ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
    _genre = TextEditingController(text: user?.favoriteGenre ?? '');
  }

  @override
  void dispose() {
    _nickname.dispose();
    _bio.dispose();
    _genre.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileCubit>().save(nickname: _nickname.text, bio: _bio.text, favoriteGenre: _genre.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (a, b) => a.savedTick != b.savedTick || (b.errorKey != null && a.errorKey != b.errorKey),
      listener: (context, state) {
        if (state.errorKey != null) {
          showSnack(context, state.errorKey!, error: true);
        } else {
          showSnack(context, 'profile_saved');
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(context.tr('edit_profile'))),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: _email,
                    enabled: false,
                    decoration: InputDecoration(labelText: context.tr('email'), prefixIcon: const Icon(Icons.email_outlined)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nickname,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: context.tr('nickname'), prefixIcon: const Icon(Icons.person_outline)),
                    validator: (v) => translateError(context, Validators.required(v)),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bio,
                    minLines: 3,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: context.tr('about_me')),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _genre,
                    decoration: InputDecoration(
                      labelText: context.tr('favorite_genre'),
                      hintText: context.tr('genre_hint'),
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: state.saving ? null : _save,
                      icon: state.saving
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: Text(context.tr('save')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
