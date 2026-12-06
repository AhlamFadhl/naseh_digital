import 'package:naseh_digital/core/result/result.dart';

abstract class ContactRepository {
  Future<Result<void>> sendMessage({
    required int userId,
    required String title,
    required String content,
  });
}
