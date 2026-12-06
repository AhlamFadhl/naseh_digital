import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:naseh_digital/app/router/route_names.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';
import 'package:naseh_digital/layout/main_shell_page.dart';
import 'package:naseh_digital/layout/view.dart';

GoRouter _createTestRouter() {
  return GoRouter(
    initialLocation: RouteNames.homePath,
    routes: [
      StatefulShellRoute.indexedStack(
        builder:
            (context, state, shell) => MainShellPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.homePath,
                name: RouteNames.home,
                builder:
                    (context, state) => _StubPage(
                      title: 'home-page',
                      actionLabel: 'open-sub',
                      onAction:
                          () => context.pushNamed(RouteNames.notification),
                    ),
              ),
              GoRoute(
                path: '/notification',
                name: RouteNames.notification,
                builder:
                    (context, state) =>
                        const _StubPage(title: 'notification-page'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chats_list',
                name: RouteNames.chatsList,
                builder:
                    (context, state) => const _StubPage(title: 'chats-page'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                name: RouteNames.account,
                builder:
                    (context, state) => const _StubPage(title: 'account-page'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                name: RouteNames.more,
                builder:
                    (context, state) => _StubPage(
                      title: 'more-page',
                      actionLabel: 'go-home',
                      onAction: () => context.goNamed(RouteNames.home),
                    ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _StubPage extends StatelessWidget {
  const _StubPage({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title),
            if (actionLabel != null)
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ),
      ),
    );
  }
}

void _expectActiveTab(WidgetTester tester, int expectedIndex) {
  final navBar = tester.widget<NavigationBottomBar>(
    find.byType(NavigationBottomBar),
  );
  expect(navBar.currentIndex, expectedIndex);

  final curvedBar = tester.widget<CurvedNavigationBar>(
    find.byType(CurvedNavigationBar),
  );
  expect(curvedBar.index, expectedIndex);

  for (var i = 0; i < curvedBar.items.length; i++) {
    final item = curvedBar.items[i];
    final isSelected = i == expectedIndex;
    expect(item.labelStyle?.color, isSelected ? chatColor : textColor);
    final svg = item.child as SvgPicture;
    expect(
      svg.colorFilter,
      ColorFilter.mode(isSelected ? Colors.white : textColor, BlendMode.srcIn),
    );
  }
}

const _homeLabel = 'الرئيسية';
const _chatsLabel = 'الاستشارات';
const _accountLabel = 'حسابي';
const _moreLabel = 'المزيد';

/// Pumps the shell (RTL, like the real app) starting on the Home tab.
Future<void> _pumpShell(WidgetTester tester) async {
  final router = _createTestRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  group('when the shell is first opened', () {
    group('given the user starts on the Home route', () {
      testWidgets('should show the Home page with the Home tab active', (
        tester,
      ) async {
        await _pumpShell(tester);

        expect(find.text('home-page'), findsOneWidget);
        _expectActiveTab(tester, 0);
      });
    });
  });

  group('when the user taps a bottom navigation tab', () {
    group('given the Home tab is active', () {
      testWidgets('should open More and move the circle to the More tab', (
        tester,
      ) async {
        await _pumpShell(tester);

        await _tapText(tester, _moreLabel);

        expect(find.text('more-page'), findsOneWidget);
        _expectActiveTab(tester, 3);
      });

      testWidgets('should open Consultations and activate its tab', (
        tester,
      ) async {
        await _pumpShell(tester);

        await _tapText(tester, _chatsLabel);

        expect(find.text('chats-page'), findsOneWidget);
        _expectActiveTab(tester, 1);
      });

      testWidgets('should open Account and activate its tab', (tester) async {
        await _pumpShell(tester);

        await _tapText(tester, _accountLabel);

        expect(find.text('account-page'), findsOneWidget);
        _expectActiveTab(tester, 2);
      });
    });

    group('given the More tab is active', () {
      testWidgets('should return to Home and move the circle back to Home', (
        tester,
      ) async {
        await _pumpShell(tester);
        await _tapText(tester, _moreLabel);

        await _tapText(tester, _homeLabel);

        expect(find.text('home-page'), findsOneWidget);
        _expectActiveTab(tester, 0);
      });
    });

    group('given the user switches across every tab in sequence', () {
      testWidgets('should keep circle, icons, and labels in sync each time', (
        tester,
      ) async {
        await _pumpShell(tester);
        const steps = [
          (_moreLabel, 'more-page', 3),
          (_homeLabel, 'home-page', 0),
          (_chatsLabel, 'chats-page', 1),
          (_accountLabel, 'account-page', 2),
          (_homeLabel, 'home-page', 0),
        ];

        for (final (label, page, index) in steps) {
          await _tapText(tester, label);
          expect(find.text(page), findsOneWidget);
          _expectActiveTab(tester, index);
        }
      });
    });
  });

  group('when the user taps the already active tab', () {
    group('given a sub-page is open inside the Home branch', () {
      testWidgets('should pop back to the Home root page', (tester) async {
        await _pumpShell(tester);
        await _tapText(tester, 'open-sub');
        expect(find.text('notification-page'), findsOneWidget);
        _expectActiveTab(tester, 0);

        await _tapText(tester, _homeLabel);

        expect(find.text('home-page'), findsOneWidget);
        _expectActiveTab(tester, 0);
      });
    });
  });

  group('when navigation to Home happens programmatically', () {
    group('given the More tab is active', () {
      testWidgets('should sync the bar to the Home tab after goNamed(home)', (
        tester,
      ) async {
        await _pumpShell(tester);
        await _tapText(tester, _moreLabel);

        await _tapText(tester, 'go-home');

        expect(find.text('home-page'), findsOneWidget);
        _expectActiveTab(tester, 0);
      });
    });
  });
}
