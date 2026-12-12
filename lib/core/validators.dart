/// Form validators: each returns an error message, or null when valid.
class Validators {
  Validators._();

  static String? required(String? value, String field) =>
      (value == null || value.trim().isEmpty) ? 'Enter your $field' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter your email';
    // ponytail: shape check only; Firebase rejects anything it can't deliver.
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())
        ? null
        : 'Enter a valid email';
  }

  /// Firebase's own minimum is 6 characters.
  static String? password(String? value) => (value == null || value.isEmpty)
      ? 'Enter a password'
      : value.length < 6
      ? 'Use at least 6 characters'
      : null;
}
