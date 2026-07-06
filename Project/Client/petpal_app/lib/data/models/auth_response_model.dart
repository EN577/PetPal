class AuthResponseModel {
  final String? accessToken;
  final String? refreshToken;
  final bool tokenUpdated;

  AuthResponseModel({
    this.accessToken,
    this.refreshToken,
    required this.tokenUpdated,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      accessToken: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?,
      tokenUpdated: json['tokenUpdated'] as bool? ?? false,
    );
  }

  bool get success => accessToken != null && accessToken!.isNotEmpty;
}
