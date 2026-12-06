import 'package:equatable/equatable.dart';
import 'package:naseh_digital/core/error/app_failure.dart';
import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';
import 'package:naseh_digital/features/consultations/domain/entities/category.dart';

enum HomeStatus { loading, loaded, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.user,
    this.categories = const [],
    this.consultants = const [],
    this.hasNewNotification = false,
    this.failure,
  });

  /// At most this many advisors are shown on the home carousel.
  static const int featuredAdvisorsLimit = 3;

  final HomeStatus status;
  final User? user;
  final List<Category> categories;
  final List<Consultant> consultants;
  final bool hasNewNotification;
  final AppFailure? failure;

  bool get isUserSuspended => failure is AccountSuspendedFailure;

  List<Consultant> get featuredConsultants =>
      consultants.take(featuredAdvisorsLimit).toList();

  bool get hasMoreAdvisors => consultants.length > featuredAdvisorsLimit;

  HomeState copyWith({
    HomeStatus? status,
    User? user,
    List<Category>? categories,
    List<Consultant>? consultants,
    bool? hasNewNotification,
    AppFailure? failure,
  }) {
    return HomeState(
      status: status ?? this.status,
      user: user ?? this.user,
      categories: categories ?? this.categories,
      consultants: consultants ?? this.consultants,
      hasNewNotification: hasNewNotification ?? this.hasNewNotification,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        categories,
        consultants,
        hasNewNotification,
        failure,
      ];
}
