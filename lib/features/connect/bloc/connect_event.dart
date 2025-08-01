abstract class ConnectEvent {}

class ConnectToPcEvent extends ConnectEvent {
  final String ip;
  final int port;
  final int timeout;

  ConnectToPcEvent(this.ip, this.port, this.timeout);
}

class SendCommandEvent extends ConnectEvent {
  final String message;

  SendCommandEvent(this.message);
}

class SendMouseMoveEvent extends ConnectEvent {
  final num dx;
  final num dy;

  SendMouseMoveEvent(this.dx, this.dy);
}

class SendLeftClickEvent extends ConnectEvent {}

class SendRightClickEvent extends ConnectEvent {}

class SendScrollEvent extends ConnectEvent {
  final double delta;
  SendScrollEvent(this.delta);
}

class SendKeyEvent extends ConnectEvent {
  final String key;
  SendKeyEvent(this.key);
}
