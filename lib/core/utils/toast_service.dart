import 'package:fluttertoast/fluttertoast.dart';

/// Shows short user-facing messages.
abstract class ToastService {
  void showMessage(String message);
}

class FluttertoastService implements ToastService {
  const FluttertoastService();

  @override
  void showMessage(String message) {
    Fluttertoast.showToast(msg: message);
  }
}
