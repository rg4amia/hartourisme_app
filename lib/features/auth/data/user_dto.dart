import '../domain/user.dart';

class UserDto {
  const UserDto(this.json);

  /// Champs utiles de la réponse, réutilisés tels quels pour le cache.
  final Map<String, dynamic> json;

  User toEntity() => User(
    id: json['id'] as String,
    firstName: json['first_name'] as String,
    lastName: json['last_name'] as String,
    email: json['email'] as String,
    emailVerified: json['email_verified'] as bool,
    isHost: json['is_host'] as bool,
    hostVerification: json['host_verification'] as String?,
  );

  Map<String, dynamic> toCache() => {
    for (final key in const [
      'id',
      'first_name',
      'last_name',
      'email',
      'email_verified',
      'is_host',
      'host_verification',
    ])
      key: json[key],
  };
}
