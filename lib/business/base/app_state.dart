import 'package:volvo/business/auth/auth_state.dart';
import 'package:volvo/business/settings/state.dart';
import 'package:volvo/business/user_requests/state.dart';
import 'package:volvo/business/volvo_data/volvo_data_state.dart';

class AppState {
  final UserRequestsState userRequests;
  final SettingsState settings;
  final AuthState auth;
  final VolvoDataState volvoData;

  AppState({
    UserRequestsState? userRequests,
    SettingsState? settings,
    AuthState? auth,
    VolvoDataState? volvoData,
  })  : userRequests = userRequests ?? const UserRequestsState(),
        settings = settings ?? const SettingsState(),
        auth = auth ?? const AuthState(),
        volvoData = volvoData ?? const VolvoDataState();

  AppState copyWith({
    UserRequestsState? userRequests,
    SettingsState? settings,
    AuthState? auth,
    VolvoDataState? volvoData,
  }) {
    return AppState(
      userRequests: userRequests ?? this.userRequests,
      settings: settings ?? this.settings,
      auth: auth ?? this.auth,
      volvoData: volvoData ?? this.volvoData,
    );
  }

  Map<String, dynamic> toJson() => {
        'userRequests': userRequests.toJson(),
        'settings': settings.toJson(),
        'auth': auth.toJson(),
      };

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      userRequests: json['userRequests'] != null
          ? UserRequestsState.fromJson(json['userRequests'])
          : const UserRequestsState(),
      settings: json['settings'] != null
          ? SettingsState.fromJson(json['settings'])
          : const SettingsState(),
      auth: json['auth'] != null
          ? AuthState.fromJson(json['auth'])
          : const AuthState(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppState &&
          runtimeType == other.runtimeType &&
          userRequests == other.userRequests &&
          settings == other.settings &&
          auth == other.auth;

  @override
  int get hashCode =>
      userRequests.hashCode ^ settings.hashCode ^ auth.hashCode;
}
