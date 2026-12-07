/// Проверка полей форм (регистрация, вход, добавление расхода).
class Validators {
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Введите имя';
    if (value.trim().length < 2) return 'Имя слишком короткое';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Введите email';
    final regExp = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!regExp.hasMatch(value.trim())) return 'Некорректный email';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Введите пароль';
    if (value.length < 6) return 'Минимум 6 символов';
    return null;
  }

  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) return 'Введите название';
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Введите сумму';
    final number = double.tryParse(value.trim().replaceAll(',', '.'));
    if (number == null) return 'Введите число';
    if (number <= 0) return 'Сумма должна быть больше 0';
    return null;
  }
}
