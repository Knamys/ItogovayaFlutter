import 'package:firebase_auth/firebase_auth.dart';

const _months = [
  'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
  'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
];

// «Сегодня · 16:00», «Завтра · 12:00», «16 декабря · 18:00»
String formatEventDate(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = DateTime(d.year, d.month, d.day).difference(today).inDays;
  final time = '${d.hour}:${d.minute.toString().padLeft(2, '0')}';
  final label = diff == 0
      ? 'Сегодня'
      : diff == 1
          ? 'Завтра'
          : '${d.day} ${_months[d.month - 1]}';
  return '$label · $time';
}

String displayNameOf(User? user) {
  final name = user?.displayName;
  if (name != null && name.isNotEmpty) return name;
  return user?.email ?? '';
}

String authErrorMessage(String code) {
  return switch (code) {
    'invalid-email' => 'Введите корректный email',
    'weak-password' => 'Пароль слишком короткий',
    'email-already-in-use' => 'Этот email уже занят',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' =>
      'Неверный email или пароль',
    _ => 'Ошибка: $code',
  };
}