import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/bootstrap.dart';
import 'package:naseh_digital/app/router/app_router.dart';
import 'package:naseh_digital/core/di/injection_container.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/register_cubit.dart';
import 'package:naseh_digital/features/auth/presentation/cubits/reset_password_cubit.dart';
import 'package:naseh_digital/features/evaluation/presentation/cubits/evaluation_cubit.dart';
import 'package:naseh_digital/core/theme/app_theme.dart';

class NasehApp extends StatefulWidget {
  const NasehApp({super.key, required this.bootstrapResult});

  final BootstrapResult bootstrapResult;

  @override
  State<NasehApp> createState() => _NasehAppState();
}

class _NasehAppState extends State<NasehApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.create(
      isLoggedIn: widget.bootstrapResult.isLoggedIn,
      isEvaluated: widget.bootstrapResult.isEvaluated,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: _providers(),
      child: MaterialApp.router(
        title: 'Ù†Ø§ØµØ­ Ø§Ù„Ø±Ù‚Ù…ÙŠ',
        theme: lightTheme,
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        locale: const Locale('ar'),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar', 'YE'), Locale('en', 'US')],
      ),
    );
  }

  List<BlocProvider> _providers() => [
    BlocProvider<EvaluationCubit>(create: (_) => sl<EvaluationCubit>()),
    BlocProvider<RegisterCubit>(create: (_) => sl<RegisterCubit>()),
    BlocProvider<ResetPasswordCubit>(create: (_) => sl<ResetPasswordCubit>()),
  ];
}
