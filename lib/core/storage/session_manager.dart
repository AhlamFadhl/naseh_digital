import 'package:naseh_digital/core/storage/local_storage.dart';
import 'package:naseh_digital/features/auth/domain/entities/project_info.dart';
import 'package:naseh_digital/features/auth/domain/entities/user.dart';

/// Single source of truth for the signed-in user and persisted session.
class SessionManager {
  SessionManager(this._storage);

  final LocalStorage _storage;
  User? _currentUser;

  User? get currentUser => _currentUser;

  int? get currentUserId =>
      _currentUser?.id ?? _storage.read<int>(StorageKeys.userId);

  bool get isLoggedIn =>
      _storage.read<bool>(StorageKeys.isLoggedIn) == true &&
      _storage.read<int>(StorageKeys.userId) != null;

  bool get isEvaluated => evaluationResult != null;

  /// Total evaluation score of the signed-in user, if they finished it.
  double? get evaluationResult {
    final userId = currentUserId;
    if (userId == null) return null;
    return _storage.read<double>(StorageKeys.evaluationResult(userId)) ??
        _currentUser?.evaluationResult;
  }

  Future<void> restoreSession() async {
    if (!isLoggedIn) return;
    _currentUser = _readPersistedUser();
  }

  Future<void> saveSession({
    required User user,
    required bool rememberMe,
    String? token,
  }) async {
    _currentUser = user;
    await _persistEvaluationResult(user);
    if (rememberMe) await _persistProfile(user, token);
    await _storage.write(StorageKeys.isLoggedIn, rememberMe);
  }

  Future<void> updateCachedUser(User user) async {
    _currentUser = user;
    if (isLoggedIn) await _persistProfile(user, null);
    await _persistEvaluationResult(user);
  }

  Future<void> clearSession() async {
    _currentUser = null;
    await _deletePersistedProfile();
    await _storage.write(StorageKeys.isLoggedIn, false);
  }

  User? _readPersistedUser() {
    final id = _storage.read<int>(StorageKeys.userId);
    if (id == null) return null;
    return User(
      id: id,
      name: _storage.read<String>(StorageKeys.userName) ?? '',
      email: _storage.read<String>(StorageKeys.userEmail) ?? '',
      phone: _storage.read<String>(StorageKeys.userPhone) ?? '',
      type: _storage.read<int>(StorageKeys.userType) ?? 0,
      evaluationResult: _storage.read<double>(StorageKeys.evaluationResult(id)),
      provider: _storage.read<String>(StorageKeys.provider) ?? 'platform',
      project: _readProject(),
    );
  }

  Future<void> _persistProfile(User user, String? token) async {
    await _storage.write(StorageKeys.userId, user.id);
    await _storage.write(StorageKeys.userName, user.name);
    await _storage.write(StorageKeys.userEmail, user.email);
    await _storage.write(StorageKeys.userPhone, user.phone);
    await _storage.write(StorageKeys.userType, user.type);
    await _storage.write(StorageKeys.provider, user.provider);
    await _persistProject(user.project);
    if (token != null && token.isNotEmpty) {
      await _storage.write(StorageKeys.pushToken, token);
    }
  }

  ProjectInfo _readProject() {
    return ProjectInfo(
      name: _storage.read<String>(StorageKeys.projectName),
      ownerName: _storage.read<String>(StorageKeys.projectOwner),
      idea: _storage.read<String>(StorageKeys.projectIdea),
      cityId: _storage.read<int>(StorageKeys.projectCity),
      directorateId: _storage.read<int>(StorageKeys.projectDirectorate),
      locationId: _storage.read<int>(StorageKeys.projectLocation),
      ageId: _storage.read<int>(StorageKeys.projectAge),
      typeId: _storage.read<int>(StorageKeys.projectType),
    );
  }

  Future<void> _persistProject(ProjectInfo p) async {
    await _storage.write(StorageKeys.projectName, p.name ?? '');
    await _storage.write(StorageKeys.projectOwner, p.ownerName);
    await _storage.write(StorageKeys.projectIdea, p.idea);
    await _storage.write(StorageKeys.projectCity, p.cityId);
    await _storage.write(StorageKeys.projectDirectorate, p.directorateId);
    await _storage.write(StorageKeys.projectLocation, p.locationId);
    await _storage.write(StorageKeys.projectAge, p.ageId);
    await _storage.write(StorageKeys.projectType, p.typeId);
  }

  Future<void> _persistEvaluationResult(User user) async {
    final result = user.evaluationResult;
    if (result == null) return;
    await _storage.write(StorageKeys.evaluationResult(user.id), result);
  }

  Future<void> _deletePersistedProfile() async {
    for (final key in _profileKeys) {
      await _storage.delete(key);
    }
  }

  static const List<String> _profileKeys = [
    StorageKeys.userId,
    StorageKeys.userName,
    StorageKeys.userEmail,
    StorageKeys.userPhone,
    StorageKeys.userType,
    StorageKeys.projectName,
    StorageKeys.pushToken,
    StorageKeys.provider,
    StorageKeys.projectOwner,
    StorageKeys.projectIdea,
    StorageKeys.projectCity,
    StorageKeys.projectDirectorate,
    StorageKeys.projectLocation,
    StorageKeys.projectAge,
    StorageKeys.projectType,
  ];
}
