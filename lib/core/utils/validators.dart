/// Pure form validators. Each returns an error message or `null` when valid.
abstract final class Validators {
  static final RegExp _emailPattern =
      RegExp(r'^[\w\.\-+]+@([\w\-]+\.)+[\w\-]{2,}$');

  static String? required(String? value, String message) =>
      _isBlank(value) ? message : null;

  static String? email(String? value) {
    if (_isBlank(value)) return 'اكتب البريد الإلكتروني';
    if (!_emailPattern.hasMatch(value!)) return 'البريد الإلكتروني غير صالح';
    return null;
  }

  static String? password(String? value) =>
      required(value, 'اكتب كلمة السر');

  static String? newPassword(String? value) =>
      required(value, 'اكتب كلمة السر الجديده');

  static String? currentPassword(String? value) =>
      required(value, 'اكتب كلمة السر الحاليه');

  static String? confirmPassword(String? value, String password) {
    if (_isBlank(value)) return 'اكتب كلمة السر الجديدة مرة أخرى';
    if (value != password) return 'كلمة السر غير متطابقة';
    return null;
  }

  static String? username(String? value) => required(value, 'ادخل الاسم ');

  static String? ownerName(String? value) =>
      required(value, 'ادخل اسم صاحب المشروع');

  static String? projectName(String? value) =>
      required(value, 'ادخل اسم المشروع');

  static String? projectIdea(String? value) =>
      required(value, 'اكتب فكرة المشروع');

  static String? location(String? value) =>
      required(value, 'اختر موقع المشروع ');

  static String? projectType(String? value) =>
      required(value, 'اختر نوع مشروعك ');

  static String? projectAge(String? value) =>
      required(value, 'اختر عمر مشروعك ');

  static String? city(String? value) => required(value, 'اختر المحافظه ');

  static String? directorate(String? value) =>
      required(value, 'اختر المديرية ');

  static String? verificationCode(String? value) =>
      required(value, 'الرجاء ادخال الكود');

  static bool _isBlank(String? value) => value == null || value.isEmpty;
}
