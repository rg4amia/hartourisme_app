enum FieldError {
  required,
  invalidEmail,
  shortPassword,
  invalidCode,
  shortDescription,
}

/// Contrôles immédiats. Le serveur reste seul juge.
abstract final class CredentialRules {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _code = RegExp(r'^\d{6}$');

  static FieldError? required(String value) =>
      value.trim().isEmpty ? FieldError.required : null;

  static FieldError? email(String value) =>
      required(value) ??
      (_email.hasMatch(value.trim()) ? null : FieldError.invalidEmail);

  static FieldError? newPassword(String value) =>
      value.length < 8 ? FieldError.shortPassword : null;

  static FieldError? code(String value) =>
      _code.hasMatch(value.trim()) ? null : FieldError.invalidCode;
}
