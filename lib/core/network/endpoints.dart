/// Server endpoint paths (relative to the configured base URL).
abstract final class ApiEndpoints {
  static const String login = 'user/login';
  static const String register = 'user/new';
  static const String checkEmail = 'email/check';
  static const String verifyEmail = 'email/verify';
  static const String sendVerificationCode = 'send/verificationcode';
  static const String checkVerificationCode = 'check/verificationcode';
  static const String newPassword = 'user/new/password';
  static const String homeData = 'home/data/get2';
  static const String categories = 'categories/get';
  static const String userQuestions = 'questions/user/get';
  static const String newQuestion = 'questions/new';
  static const String favoriteQuestion = 'questions/fav';
  static const String questionResponses = 'responses/questions/get';
  static const String readQuestionResponses = 'responses/questions/read';
  static const String newResponse = 'responses/new';
  static const String newReview = 'reviews/new';
  static const String userNotifications = 'notifications/user/get';
  static const String updateUser = 'user/update';
  static const String updateProject = 'user/project/update';
  static const String changePassword = 'user/changepass';
  static const String evaluations = 'evaluation/get/all';
  static const String evaluationResults = 'evaluation/result/get';
  static const String newEvaluationResult = 'evaluation/result/new';
  static const String newMessage = 'message/new';
}
