import 'package:equatable/equatable.dart';

class AppSession extends Equatable {
  const AppSession({
    required this.accessToken,
    required this.refreshToken,
  });

  final String accessToken;
  final String refreshToken;

  @override
  List<Object?> get props => [accessToken, refreshToken];
}
