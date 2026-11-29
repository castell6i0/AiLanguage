abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _code = RegExp(r'^\d{6,10}$');

  static bool isCode(String value) => _code.hasMatch(value.trim());

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  static bool isPassword(String value) => value.length >= 6;

  static bool isName(String value) => value.trim().isNotEmpty;

  static bool isShortName(String value) => value.trim().length <= 40;
}
