/// Валидаторы форм. Возвращают КЛЮЧ локализации ошибки или null, если значение корректно.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[\w\.\+\-]+@[\w\-]+(\.[\w\-]+)+$');

  static String? required(String? v) => (v == null || v.trim().isEmpty) ? 'val_required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'val_required';
    return _email.hasMatch(v.trim()) ? null : 'val_email';
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'val_required';
    return v.length < 6 ? 'val_password_short' : null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'val_required';
    return v == original ? null : 'val_password_mismatch';
  }

  /// Целое число >= [min]. Пустое значение допустимо, если [allowEmpty].
  static String? integer(String? v, {int min = 0, int? max, bool allowEmpty = false}) {
    if (v == null || v.trim().isEmpty) return allowEmpty ? null : 'val_required';
    final n = int.tryParse(v.trim());
    if (n == null) return 'val_number';
    if (n < min) return 'val_number_min';
    if (max != null && n > max) return 'val_number_max';
    return null;
  }
}
