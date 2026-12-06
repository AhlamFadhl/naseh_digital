import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:naseh_digital/core/storage/session_manager.dart';
import 'package:naseh_digital/features/home/domain/entities/home_dashboard.dart';
import 'package:naseh_digital/features/home/domain/repositories/last_seen_notification_store.dart';
import 'package:naseh_digital/features/home/domain/usecases/fetch_home_dashboard_usecase.dart';
import 'package:naseh_digital/features/home/presentation/cubits/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required FetchHomeDashboardUseCase fetchDashboard,
    required SessionManager session,
    required LastSeenNotificationStore lastSeenNotification,
  })  : _fetchDashboard = fetchDashboard,
        _session = session,
        _lastSeen = lastSeenNotification,
        super(HomeState(user: session.currentUser));

  final FetchHomeDashboardUseCase _fetchDashboard;
  final SessionManager _session;
  final LastSeenNotificationStore _lastSeen;

  /// Loads the dashboard, showing the loading indicator.
  Future<void> load() {
    emit(state.copyWith(status: HomeStatus.loading));
    return refresh();
  }

  /// Reloads the dashboard (used by pull-to-refresh).
  Future<void> refresh() async {
    final result = await _fetchDashboard();
    emit(result.fold(
      onSuccess: _loadedState,
      onFailure: (failure) =>
          state.copyWith(status: HomeStatus.failure, failure: failure),
    ));
  }

  /// Called when the user opens the notifications screen.
  void markNotificationsSeen() {
    emit(state.copyWith(hasNewNotification: false));
  }

  HomeState _loadedState(HomeDashboard dashboard) {
    final latest = dashboard.latestNotificationId;
    return state.copyWith(
      status: HomeStatus.loaded,
      user: _session.currentUser,
      categories: dashboard.categories,
      consultants: dashboard.consultants,
      hasNewNotification: latest != null && latest > _lastSeen.read(),
    );
  }
}
