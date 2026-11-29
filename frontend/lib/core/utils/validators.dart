class Validators {
  Validators._();

  static String? Function(String?)? get userName => null;
  static String? email(String? v) {
    if (v == null || v.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return 'Enter a valid email';
    return null;
  }
  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Minimum 8 characters';
    if (!RegExp(r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&#]).{8,}$').hasMatch(v)) {
      return 'Use uppercase, lowercase, number & special char';
    }
    return null;
  }
  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Please confirm password';
    if (v != original) return 'Passwords do not match';
    return null;
  }
  static String? required(String? v, [String? field]) {
    if (v == null || v.trim().isEmpty) return '${field ?? 'This field'} is required';
    return null;
  }
  static String? phone(String? v) {
    if (v == null || v.isEmpty) return 'Phone is required';
    if (!RegExp(r'^03\d{9}$').hasMatch(v)) return 'Must be 03XXXXXXXXX';
    return null;
  }
  static String? username(String? v) {
    if (v == null || v.isEmpty) return 'Username required';
    if (v.length <= 3) return 'Must be more than 3 characters';
    return null;
  }
}