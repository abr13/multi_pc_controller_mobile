import 'package:flutter_bloc/flutter_bloc.dart';

import 'connect_event.dart';
import 'connect_state.dart';
import '../../../core/network/tcp_client.dart';
import '../../../core/logger/app_logger.dart';

class ConnectBloc extends Bloc<ConnectEvent, ConnectState> {
  final TcpClient _client = TcpClient();

  ConnectBloc() : super(ConnectInitial()) {
    on<ConnectToPcEvent>(_onConnect);
    on<SendCommandEvent>(_onSendCommand);
    on<SendMouseMoveEvent>(_onSendMouseMove);
    on<SendLeftClickEvent>(_onSendLeftClick);
    on<SendRightClickEvent>(_onSendRightClick);
    on<SendScrollEvent>(_onSendScroll);
    on<SendKeyEvent>(_onSendKey);
    on<_InternalStatusChanged>(_onInternalStatusChanged);


    _client.statusStream.listen((status) {
      switch (status) {
        case ConnectionStatus.connecting:
          add(_InternalStatusChanged(ConnectLoading()));
          break;
        case ConnectionStatus.connected:
          add(_InternalStatusChanged(ConnectSuccess()));
          break;
        case ConnectionStatus.disconnected:
          add(_InternalStatusChanged(ConnectInitial()));
          break;
        case ConnectionStatus.error:
          add(_InternalStatusChanged(ConnectFailure('Connection error')));
          break;
      }
    });
  }

  Future<void> _onConnect(
    ConnectToPcEvent event,
    Emitter<ConnectState> emit,
  ) async {
    // Directly set loading — the stream will update it too
    emit(ConnectLoading());
    try {
      await _client.connect(event.ip, event.port, event.timeout);
    } catch (e) {
      AppLogger.e(e.toString());
      emit(ConnectFailure(e.toString()));
    }
  }

  void _onSendCommand(SendCommandEvent event, Emitter<ConnectState> emit) {
    _client.send(event.message);
  }

  void _onSendMouseMove(SendMouseMoveEvent event, Emitter<ConnectState> emit) {
    _client.sendMove(event.dx, event.dy);
  }

  void _onSendLeftClick(SendLeftClickEvent event, Emitter<ConnectState> emit) {
    _client.sendLeftClick();
  }

  void _onSendRightClick(
    SendRightClickEvent event,
    Emitter<ConnectState> emit,
  ) {
    _client.sendRightClick();
  }

  void _onSendScroll(SendScrollEvent event, Emitter<ConnectState> emit) {
    _client.sendScroll(event.delta);
  }

  void _onSendKey(SendKeyEvent event, Emitter<ConnectState> emit) {
    _client.sendKey(event.key);
  }

  void _onInternalStatusChanged(
    _InternalStatusChanged event,
    Emitter<ConnectState> emit,
  ) {
    emit(event.state);
  }

  @override
  Future<void> close() {
    _client.dispose();
    return super.close();
  }
}

// Internal event
class _InternalStatusChanged extends ConnectEvent {
  final ConnectState state;
  _InternalStatusChanged(this.state);
}
