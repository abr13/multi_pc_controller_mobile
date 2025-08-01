import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../settings/data/model/recent_connection_model.dart';
import '../../../settings/data/model/settings_model.dart';
import '../../bloc/connect_bloc.dart';
import '../../bloc/connect_event.dart';
import '../../bloc/connect_state.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  State<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<ConnectionScreen> {
  final TextEditingController _ipController = TextEditingController(
    text: '192.168.1.16',
  );
  final TextEditingController _portController = TextEditingController(
    text: '4040',
  );
  final _formKey = GlobalKey<FormState>();

  late final ConnectionStorage _connectionStorage;
  List<RecentConnection> _recentConnections = [];
  late AppSettings _appSettings;

  @override
  void initState() {
    super.initState();
    _connectionStorage = ConnectionStorage();
    _initializeSettings();
  }

  void _initializeSettings() async {
    _appSettings = await AppSettings.load();
    _loadConnections();

    // ✅ Auto-connect if enabled
    if (_appSettings.connection.autoConnect && _recentConnections.isNotEmpty) {
      final conn = _recentConnections.first;
      _ipController.text = conn.ip;
      _portController.text = conn.port.toString();

      context.read<ConnectBloc>().add(
        ConnectToPcEvent(conn.ip, conn.port, _appSettings.connection.timeout),
      );

      if (_appSettings.logging.enabled) {
        debugPrint(
          '[${_appSettings.logging.level}] Auto-connecting to ${conn.ip}:${conn.port}',
        );
      }
    }
  }

  void _loadConnections() async {
    final list = await _connectionStorage.getConnections();
    setState(() {
      _recentConnections = list;
    });
  }

  Future<void> _clearConnections() async {
    await _connectionStorage.clearConnections();
    _loadConnections();

    if (_appSettings.logging.enabled) {
      debugPrint('[${_appSettings.logging.level}] Cleared recent connections.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectBloc, ConnectState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('PC Connections'),
            backgroundColor: Colors.green.shade700,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.green.shade50, Colors.white],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Connection form
                  _buildConnectionForm(state),

                  const SizedBox(height: 30),

                  // Connection history
                  Expanded(child: _buildConnectionHistory()),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildConnectionForm(ConnectState state) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.computer, color: Colors.green.shade700),
                const SizedBox(width: 8),
                const Text(
                  'Connect to PC',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // IP Address field
            TextFormField(
              controller: _ipController,
              decoration: InputDecoration(
                labelText: 'IP Address',
                hintText: '192.168.1.16',
                prefixIcon: const Icon(Icons.language),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter IP address';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Port field
            TextFormField(
              controller: _portController,
              decoration: InputDecoration(
                labelText: 'Port',
                hintText: '4040',
                prefixIcon: const Icon(Icons.settings_ethernet),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter port number';
                }
                final port = int.tryParse(value);
                if (port == null || port < 1 || port > 65535) {
                  return 'Please enter a valid port number (1-65535)';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // Connect button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state is ConnectLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          final ip = _ipController.text.trim();
                          final port = int.parse(_portController.text.trim());

                          context.read<ConnectBloc>().add(
                            ConnectToPcEvent(
                              ip,
                              port,
                              _appSettings.connection.timeout,
                            ),
                          );

                          final conn = RecentConnection(
                            ip: ip,
                            port: port,
                            name: 'Manual',
                            lastUsed: DateTime.now(),
                          );
                          await _connectionStorage.saveConnection(conn);
                          _loadConnections();

                          if (_appSettings.logging.enabled) {
                            debugPrint(
                              '[${_appSettings.logging.level}] Manual connect to $ip:$port',
                            );
                          }
                        }
                      },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: state is ConnectLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Connect',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            // Status messages
            if (state is ConnectSuccess) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Successfully connected to ${_ipController.text}:${_portController.text}',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (state is ConnectFailure) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Connection failed: ${state.error}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionHistory() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.history, color: Colors.blue.shade700),
                  const SizedBox(width: 8),
                  const Text(
                    'Recent Connections',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              IconButton(
                tooltip: 'Clear history',
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                onPressed: _recentConnections.isEmpty
                    ? null
                    : _clearConnections,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Wrap in Flexible so Column can size properly
          _recentConnections.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'No recent connections yet',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ),
                )
              : Flexible(
                  child: ListView.builder(
                    itemCount: _recentConnections.length,
                    itemBuilder: (context, index) {
                      final connection = _recentConnections[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green.shade100,
                          child: Icon(
                            Icons.computer,
                            color: Colors.green.shade700,
                          ),
                        ),
                        title: Text(connection.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${connection.ip}:${connection.port}'),
                            Text(
                              _formatTimeAgo(connection.lastUsed),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.connect_without_contact),
                          onPressed: () async {
                            _ipController.text = connection.ip;
                            _portController.text = connection.port.toString();

                            context.read<ConnectBloc>().add(
                              ConnectToPcEvent(
                                connection.ip,
                                connection.port,
                                _appSettings.connection.timeout,
                              ),
                            );

                            await _connectionStorage.saveConnection(
                              RecentConnection(
                                ip: connection.ip,
                                port: connection.port,
                                name: connection.name,
                                lastUsed: DateTime.now(),
                              ),
                            );
                            _loadConnections();

                            if (_appSettings.logging.enabled) {
                              debugPrint(
                                '[${_appSettings.logging.level}] History connect to ${connection.ip}:${connection.port}',
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${(diff.inDays / 7).floor()} weeks ago';
  }
}
