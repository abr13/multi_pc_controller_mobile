import 'dart:async';
import 'dart:io';

import '../logger/app_logger.dart';

enum ConnectionStatus { disconnected, connecting, connected, error }

class TcpClient {
  Socket? _socket;
  String? _connectedIp;

  final _statusController = StreamController<ConnectionStatus>.broadcast();

  Stream<ConnectionStatus> get statusStream => _statusController.stream;

  Future<void> connect(String ip, int port, int timeout) async {
    _statusController.add(ConnectionStatus.connecting);
    AppLogger.i('Attempting connection to $ip:$port...');

    try {
      _socket = await Socket.connect(
        ip,
        port,
        timeout: Duration(seconds: timeout),
      );
      _connectedIp = ip;

      _statusController.add(ConnectionStatus.connected);
      AppLogger.i(
        '✅ Connected to: ${_socket!.remoteAddress.address}:${_socket!.remotePort}',
      );

      _socket!.listen(
        (data) {
          final message = String.fromCharCodes(data).trim();
          AppLogger.i('Received: $message');
        },
        onDone: () {
          AppLogger.i('🔌 Connection closed by server: $_connectedIp');
          _statusController.add(ConnectionStatus.disconnected);
        },
        onError: (error) {
          AppLogger.e('❌ Connection error: $error');
          _statusController.add(ConnectionStatus.error);
        },
      );
    } catch (e) {
      _statusController.add(ConnectionStatus.error);
      rethrow;
    }
  }

  void send(String message) {
    if (_socket != null) {
      AppLogger.i('🚀 Sending to $_connectedIp: $message');
      _socket?.write('$message\n');
    } else {
      AppLogger.w('⚠️ Tried to send but no active connection');
    }
  }

  /// Send relative mouse move
  void sendMove(num dx, num dy) {
    AppLogger.i('🖱️ Sending mouse move: dx=$dx, dy=$dy');
    send('MOVE:$dx,$dy');
  }

  /// Send left click
  void sendLeftClick() {
    AppLogger.i('🖱️ Sending left click');
    send('LEFT_CLICK');
  }

  /// Send right click
  void sendRightClick() {
    AppLogger.i('🖱️ Sending right click');
    send('RIGHT_CLICK');
  }

  /// Send scroll wheel
  void sendScroll(double delta) {
    AppLogger.i('🖱️ Sending scroll: delta=$delta');
    send('SCROLL:$delta');
  }

  /// Send keyboard key
  void sendKey(String key) {
    AppLogger.i('⌨️ Sending key: $key');
    send('KEY:$key');
  }

  void disconnect() {
    AppLogger.i('🔌 Closing connection to $_connectedIp...');
    _socket?.close();
    _socket = null;
    _connectedIp = null;
    _statusController.add(ConnectionStatus.disconnected);
  }

  void dispose() {
    _statusController.close();
  }
}
