import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/core/utils/formatters.dart';
import 'package:naseh_digital/features/account/presentation/widgets/account_widgets.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/auth/domain/usecases/logout_user_usecase.dart';
import 'package:naseh_digital/core/theme/app_images.dart';
import 'package:naseh_digital/core/widgets/my_text.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = sl<SessionManager>();
    final isEvaluated = session.isEvaluated;
    return Scaffold(
      appBar: buildAccountAppBar(context, 'حسابي', showBackButton: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _ProfileHeader(user: session.currentUser),
            const SizedBox(height: 40),
            ..._menu(context, isEvaluated),
          ],
        ),
      ),
    );
  }

  List<Widget> _menu(BuildContext context, bool isEvaluated) {
    return [
      AccountMenuItem(
        title: 'بياناتي الشخصية',
        svgImage: AppImages.person1,
        onTap: () => context.pushNamed(RouteNames.personalData),
      ),
      const SizedBox(height: 4),
      AccountMenuItem(
        title: 'بيانات المشروع',
        svgImage: AppImages.project1,
        onTap: () => context.pushNamed(RouteNames.projectData),
      ),
      const SizedBox(height: 4),
      AccountMenuItem(
        title: isEvaluated ? 'نتيجة تقييم المشروع' : 'قيم مشروعك',
        svgImage: AppImages.result,
        onTap: () => context.pushNamed(
          isEvaluated ? RouteNames.evaluationResult : RouteNames.evaluation,
        ),
      ),
      const SizedBox(height: 4),
      Divider(color: dividerColor.withValues(alpha: 0.22)),
      const SizedBox(height: 4),
      AccountMenuItem(
        title: 'تعديل كلمة المرور',
        svgImage: AppImages.logout1,
        onTap: () => context.pushNamed(RouteNames.changePassword),
      ),
      const SizedBox(height: 4),
      AccountMenuItem(
        title: 'تسجيل الخروج',
        svgImage: AppImages.password1,
        onTap: () => _logout(context),
      ),
    ];
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await confirmLogout(context);
    if (!confirmed || !context.mounted) return;
    await sl<LogoutUserUseCase>()();
    if (context.mounted) context.go(RouteNames.firstPath);
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: lightColor2,
          child: MyText(
            initialsOf(user?.name ?? ''),
            fontSize: 40,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        MyText(user?.name ?? '', fontSize: 20, fontWeight: FontWeight.w700),
        MyText(user?.email ?? '', color: grayTextColor2),
      ],
    );
  }
}
