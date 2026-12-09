import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/keyboard_dismiss_observer.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/features/account/presentation/pages/account_page.dart';
import 'package:naseh_digital/features/account/presentation/pages/change_password_page.dart';
import 'package:naseh_digital/features/account/presentation/pages/personal_data_page.dart';
import 'package:naseh_digital/features/account/presentation/pages/project_data_page.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/advisors/presentation/pages/advisor_details_page.dart';
import 'package:naseh_digital/features/advisors/presentation/pages/advisors_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/enter_email_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/first_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/login_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/new_password_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/project_setup_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/register_email_verification_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/register_page.dart';
import 'package:naseh_digital/features/auth/presentation/pages/verification_code_page.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';
import 'package:naseh_digital/features/consultations/domain/entities/consultation.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/ask_consultation_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/categories_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/category_consultants_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/chat_details_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/chats_list_page.dart';
import 'package:naseh_digital/features/consultations/presentation/pages/consultation_sent_page.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_finish_page.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_progress_page.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_question_page.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_result_page.dart';
import 'package:naseh_digital/features/evaluation/presentation/pages/evaluation_start_page.dart';
import 'package:naseh_digital/features/home/presentation/pages/home_page.dart';
import 'package:naseh_digital/features/more/presentation/pages/about_page.dart';
import 'package:naseh_digital/features/more/presentation/pages/contact_page.dart';
import 'package:naseh_digital/features/more/presentation/pages/faq_page.dart';
import 'package:naseh_digital/features/more/presentation/pages/more_page.dart';
import 'package:naseh_digital/features/more/presentation/pages/services_page.dart';
import 'package:naseh_digital/features/notifications/presentation/pages/notifications_page.dart';
import 'package:naseh_digital/layout/main_shell_page.dart';

/// Builds the app's single [GoRouter].
abstract final class AppRouter {
  static GoRouter create({
    required bool isLoggedIn,
    required bool isEvaluated,
  }) {
    return GoRouter(
      observers: [KeyboardDismissObserver()],
      initialLocation: _initialLocation(isLoggedIn, isEvaluated),
      routes: [
        ..._authRoutes(),
        ..._evaluationRoutes(),
        ..._fullScreenRoutes(),
        _mainShellRoute(),
      ],
    );
  }

  static String _initialLocation(bool isLoggedIn, bool isEvaluated) {
    if (!isLoggedIn) return RouteNames.firstPath;
    return isEvaluated ? RouteNames.homePath : RouteNames.evaluationPath;
  }

  static GoRoute _route(
    String name,
    GoRouterWidgetBuilder builder, {
    String? path,
  }) {
    return GoRoute(path: path ?? '/$name', name: name, builder: builder);
  }

  static StatefulShellBranch _branch(List<RouteBase> routes) {
    return StatefulShellBranch(
      observers: [KeyboardDismissObserver()],
      routes: routes,
    );
  }

  static StatefulShellRoute _mainShellRoute() {
    return StatefulShellRoute.indexedStack(
      builder:
          (context, state, navigationShell) =>
              MainShellPage(navigationShell: navigationShell),
      branches: [
        _branch([
          _route(RouteNames.home, (c, s) => const HomePage()),
          _route(
            RouteNames.advisors,
            (c, s) => AdvisorsPage(consultants: s.extra as List<Consultant>),
          ),
          _route(RouteNames.notification, (c, s) => const NotificationsPage()),
        ]),
        _branch([
          _route(RouteNames.chatsList, (c, s) => const ChatsListPage()),
        ]),
        _branch([
          _route(RouteNames.account, (c, s) => const AccountPage()),
          _route(RouteNames.personalData, (c, s) => const PersonalDataPage()),
          _route(RouteNames.projectData, (c, s) => const ProjectDataPage()),
          _route(
            RouteNames.changePassword,
            (c, s) => const ChangePasswordPage(),
          ),
        ]),
        _branch([
          _route(RouteNames.more, (c, s) => const MorePage()),
          _route(RouteNames.services, (c, s) => const ServicesPage()),
          _route(RouteNames.about, (c, s) => const AboutUS()),
        ]),
      ],
    );
  }

  static List<GoRoute> _authRoutes() => [
    GoRoute(
      path: RouteNames.firstPath,
      builder: (context, state) => const FirstPage(),
    ),
    _route(RouteNames.login, (context, state) => const LoginPage()),
    _route(RouteNames.register, (context, state) => const RegisterPage()),
    _route(
      RouteNames.registerVerification,
      (context, state) => const RegisterEmailVerificationPage(),
    ),
    _route(
      RouteNames.createProject,
      (context, state) => const ProjectSetupPage(),
    ),
    _route(RouteNames.enterEmail, (context, state) => const EnterEmailPage()),
    _route(
      RouteNames.verificationCode,
      (context, state) => VerificationCodePage(email: state.extra as String),
    ),
    _route(
      RouteNames.newPassword,
      (context, state) => NewPasswordPage(email: state.extra as String),
    ),
  ];

  static List<GoRoute> _evaluationRoutes() => [
    _route(RouteNames.evaluation, (c, s) => const EvaluationStartPage()),
    _route(
      RouteNames.evaluationQuestion,
      (c, s) => const EvaluationQuestionPage(),
    ),
    _route(
      RouteNames.evaluationFinish,
      (c, s) => EvaluationFinishPage(
        groupId: int.tryParse(s.pathParameters['grpNo'] ?? '') ?? 0,
        groupName: s.pathParameters['title'] ?? '',
      ),
      path: '/evaluation_finish/:grpNo/:title',
    ),
    _route(RouteNames.evaluationResult, (c, s) => const EvaluationResultPage()),
    _route(
      RouteNames.evaluationProgress,
      (c, s) => const EvaluationProgressPage(),
    ),
  ];

  static List<GoRoute> _fullScreenRoutes() => [
    _route(
      RouteNames.advisorDetails,
      (c, s) => AdvisorDetailsPage(consultant: s.extra as Consultant),
    ),
    _route(
      RouteNames.categories,
      (c, s) => CategoriesPage(categories: _extraAs<List<Category>>(s)),
    ),
    _route(
      RouteNames.categoryConsultants,
      (c, s) => CategoryConsultantsPage(category: s.extra as Category),
    ),
    _route(RouteNames.askConsultation, (c, s) {
      final extra = s.extra;
      if (extra is AskConsultationArgs) {
        return AskConsultationPage(
          category: extra.category,
          consultant: extra.consultant,
        );
      }
      return AskConsultationPage(category: extra as Category);
    }),
    _route(RouteNames.sentQuestion, (c, s) => const ConsultationSentPage()),
    _route(
      RouteNames.chat,
      (c, s) => ChatDetailsPage(consultation: s.extra as Consultation),
    ),
    _route(RouteNames.contact, (c, s) => const ContactPage()),
    _route(RouteNames.faq, (c, s) => FAQPage()),
  ];

  /// Returns `state.extra` when it has type [T], otherwise `null`.
  static T? _extraAs<T>(GoRouterState state) {
    final extra = state.extra;
    return extra is T ? extra : null;
  }
}
