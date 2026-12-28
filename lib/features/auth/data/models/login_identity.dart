/// Turns a member's name into the email their account uses.
///
/// The member never sees or types an email: the app derives it from the name
/// they type, so "Ahmed  Ali" always maps to ahmed.ali@teampulse.app.
class LoginIdentity {
  const LoginIdentity._();

  static const String domain = 'teampulse.app';

  /// Returns null when the name has no Latin letters or digits to build an
  /// email from, which the login screen reports instead of guessing.
  static String? emailForName(String name) {
    final handle = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '.')
        .replaceAll(RegExp(r'[^a-z0-9.]'), '')
        .replaceAll(RegExp(r'\.{2,}'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    if (handle.isEmpty) return null;
    return '$handle@$domain';
  }
}
