/// Hides the middle of an email's local part (e.g. `ab***yz@mail.com`).
/// Returns the input unchanged when it cannot be masked safely.
String maskEmail(String email) {
  final atIndex = email.indexOf('@');
  if (atIndex <= 0) return email;
  final local = email.substring(0, atIndex);
  final visible = local.length <= 4 ? 1 : 2;
  if (local.length <= visible * 2) return email;
  final hidden = '*' * (local.length - visible * 2);
  final maskedLocal =
      '${local.substring(0, visible)}$hidden${local.substring(local.length - visible)}';
  return '$maskedLocal${email.substring(atIndex)}';
}

/// Converts Arabic-Indic digits to Western digits.
String normalizeArabicDigits(String input) {
  const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var result = input;
  for (var i = 0; i < arabic.length; i++) {
    result = result.replaceAll(arabic[i], '$i');
  }
  return result;
}

/// Initials of the first two words of [name] (e.g. Ali Hassan -> AH).
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((w) => w[0]).join().toUpperCase();
}
