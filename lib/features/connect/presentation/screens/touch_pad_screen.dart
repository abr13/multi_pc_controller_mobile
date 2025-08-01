import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../settings/data/model/recent_connection_model.dart';
import '../../../settings/data/model/settings_model.dart';
import '../../bloc/connect_bloc.dart';
import '../../bloc/connect_event.dart';
import '../../bloc/connect_state.dart';
import '../components/enhanced_touch_pad.dart';
import '../components/keyboard_controller.dart';

class TouchPadScreen extends StatefulWidget {
  const TouchPadScreen({super.key});

  @override
  State<TouchPadScreen> createState() => _TouchPadScreenState();
}

class _TouchPadScreenState extends State<TouchPadScreen> {
  late Future<AppSettings> _settingsFuture;
  List<RecentConnection> _recentConnections = [];
  late final ConnectionStorage _connectionStorage;

  AppSettings? _lastSettings;

  @override
  void initState() {
    super.initState();
    _settingsFuture = AppSettings.load();

    _loadConnections();
  }

  void _loadConnections() async {
    _connectionStorage = ConnectionStorage();
    final list = await _connectionStorage.getConnections();
    setState(() {
      _recentConnections = list;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppSettings>(
      future: _settingsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Error loading settings: ${snapshot.error}'),
            ),
          );
        }

        final settings = snapshot.data ?? AppSettings.defaults();
        _lastSettings = settings;

        return BlocBuilder<ConnectBloc, ConnectState>(
          builder: (context, state) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Touch Pad Controller'),
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                elevation: 0,
                actions: [
                  IconButton(
                    icon: Icon(
                      state is ConnectSuccess ? Icons.wifi : Icons.wifi_off,
                      color: state is ConnectSuccess
                          ? Colors.greenAccent
                          : Colors.redAccent,
                    ),
                    onPressed: () {
                      final bloc = context.read<ConnectBloc>();

                      if (state is! ConnectSuccess) {
                        // Not connected — try reconnect to last
                        final s = _lastSettings!;
                        if (_recentConnections.isNotEmpty) {
                          bloc.add(
                            ConnectToPcEvent(
                              _recentConnections.first.ip,
                              _recentConnections.first.port,
                              s.connection.timeout,
                            ),
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Connecting to last saved PC...'),
                              backgroundColor: Colors.blue,
                            ),
                          );
                        }
                      } else {
                        // Already connected — show toast only
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Already connected'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              body: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.blue.shade50, Colors.white],
                  ),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              KeyboardController(
                                onKeyPress: (key) {
                                  context.read<ConnectBloc>().add(
                                    SendKeyEvent(key),
                                  );
                                },
                                onKeyRelease: (key) {
                                  debugPrint('Key released: $key');
                                },
                              ),
                              EnhancedTouchPad(
                                onMouseMove: (dx, dy) {
                                  context.read<ConnectBloc>().add(
                                    SendMouseMoveEvent(dx.toInt(), dy.toInt()),
                                  );
                                },
                                onScroll: (delta) {
                                  context.read<ConnectBloc>().add(
                                    SendScrollEvent(delta),
                                  );
                                },
                                onZoom: (scale) {
                                  debugPrint('[Zoom] $scale');
                                },
                                mouseSettings: settings.mouse,
                                feedbackSettings: settings.feedback,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
