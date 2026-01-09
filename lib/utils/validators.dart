typedef Validator = String? Function(String? value);

class Validators {
  static Validator required(String message) => (value) {
        if (value == null || value.trim().isEmpty) return message;
        return null;
      };

  static Validator minLength(int length, String message) => (value) {
        if ((value ?? '').length < length) return message;
        return null;
      };

  static Validator email(String message) => (value) {
        final v = value ?? '';
        final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
        if (!re.hasMatch(v)) return message;
        return null;
      };
}
