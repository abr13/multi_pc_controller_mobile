abstract class ConnectState {}

class ConnectInitial extends ConnectState {}

class ConnectLoading extends ConnectState {}

class ConnectSuccess extends ConnectState {}

class ConnectFailure extends ConnectState {
  final String error;

  ConnectFailure(this.error);
}
