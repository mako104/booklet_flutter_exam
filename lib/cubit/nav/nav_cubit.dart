import 'package:flutter_bloc/flutter_bloc.dart';

/// Индекс выбранной вкладки главного экрана (0 библиотека, 1 каталог, 2 цели, 3 профиль).
class NavCubit extends Cubit<int> {
  NavCubit() : super(0);

  static const tabs = ['library', 'catalog', 'goals', 'profile'];

  void select(int index) => emit(index);

  /// Переход по имени вкладки (используется при нажатии на push-уведомление).
  void selectByName(String? name) {
    final i = tabs.indexOf(name ?? '');
    if (i >= 0) emit(i);
  }
}
