/// Raw user payload as returned by the backend (snake_case keys).
class UserDto {
  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.type,
    required this.stop,
    this.phone,
    this.password = '',
    this.result,
    this.questionCount = 0,
    this.provider = 'platform',
    this.projectName,
    this.projectOwner,
    this.projectIdea,
    this.projectCity,
    this.projectDirectorate,
    this.projectLocation,
    this.projectAge,
    this.projectType,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['usr_id'] as int,
      name: json['usr_name'] as String,
      email: json['usr_email'] as String,
      type: json['usr_type'] as int,
      stop: json['usr_stop'] as int,
      phone: json['usr_phone'] as String?,
      password: (json['usr_pass'] as String?) ?? '',
      result: double.tryParse('${json['usr_result']}'),
      questionCount: (json['count_question'] as int?) ?? 0,
      provider: (json['provider'] as String?) ?? 'platform',
      projectName: json['prj_name'] as String?,
      projectOwner: json['prj_woner'] as String?,
      projectIdea: json['prj_idea'] as String?,
      projectCity: json['prj_city'] as int?,
      projectDirectorate: json['prj_drct'] as int?,
      projectLocation: json['prj_location'] as int?,
      projectAge: json['prj_age'] as int?,
      projectType: json['prj_type'] as int?,
    );
  }

  final int id;
  final String name;
  final String email;
  final int type;
  final int stop;
  final String? phone;
  final String password;
  final double? result;
  final int questionCount;
  final String provider;
  final String? projectName;
  final String? projectOwner;
  final String? projectIdea;
  final int? projectCity;
  final int? projectDirectorate;
  final int? projectLocation;
  final int? projectAge;
  final int? projectType;
}
