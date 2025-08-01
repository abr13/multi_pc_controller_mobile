import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../settings/presentation/screens/settings_screen.dart';
import '../../bloc/connect_bloc.dart';
import '../../bloc/connect_state.dart';
import 'connection_screen.dart';
import 'devices_screen.dart';
import 'touch_pad_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Color _statusColor(ConnectState state) {
    if (state is ConnectLoading) return Colors.orange;
    if (state is ConnectSuccess) return Colors.green;
    if (state is ConnectFailure) return Colors.red.shade700;
    return Colors.red.shade300;
  }

  IconData _statusIcon(ConnectState state) {
    if (state is ConnectLoading) return Icons.wifi_tethering;
    if (state is ConnectSuccess) return Icons.wifi;
    if (state is ConnectFailure) return Icons.error;
    return Icons.wifi_off;
  }

  String _statusText(ConnectState state) {
    if (state is ConnectLoading) return 'Connecting...';
    if (state is ConnectSuccess) return 'Connected';
    if (state is ConnectFailure) return 'Failed';
    return 'Disconnected';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectBloc, ConnectState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Multi-PC Controller'),
            backgroundColor: Colors.blue.shade700,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              // Connection status indicator
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _statusColor(state),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_statusIcon(state), color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _statusText(state),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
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
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Welcome section
                  _buildWelcomeSection(state),

                  const SizedBox(height: 30),

                  // Main action cards
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: [
                        _buildActionCard(
                          context,
                          icon: Icons.touch_app,
                          title: 'Touch Pad',
                          subtitle: 'Advanced mouse & keyboard control',
                          color: Colors.blue,
                          onTap: () {
                            // if (state is ConnectSuccess) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const TouchPadScreen(),
                                ),
                              );
                            // } else {
                            //   _showConnectionRequiredDialog(context);
                            // }
                          },
                        ),
                        _buildActionCard(
                          context,
                          icon: Icons.wifi,
                          title: 'Connections',
                          subtitle: 'Manage PC connections',
                          color: Colors.green,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ConnectionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          icon: Icons.devices,
                          title: 'Devices',
                          subtitle: 'View connected devices',
                          color: Colors.orange,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const DevicesScreen(),
                              ),
                            );
                          },
                        ),
                        _buildActionCard(
                          context,
                          icon: Icons.settings,
                          title: 'Settings',
                          subtitle: 'Configure app preferences',
                          color: Colors.purple,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Quick status
                  if (state is ConnectSuccess) ...[
                    const SizedBox(height: 20),
                    _buildQuickStatus(state),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeSection(ConnectState state) {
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
        children: [
          Icon(
            state is ConnectSuccess ? Icons.check_circle : Icons.computer,
            size: 48,
            color: state is ConnectSuccess ? Colors.green : Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            state is ConnectSuccess ? 'Ready to Control' : 'Connect to PC',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            state is ConnectSuccess
                ? 'Your PC is connected and ready for remote control'
                : 'Connect to your PC to start remote control',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStatus(ConnectState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connected',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Tap "Touch Pad" to start controlling your PC',
                  style: TextStyle(color: Colors.green.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showConnectionRequiredDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Connection Required'),
        content: const Text(
          'Please connect to a PC first before using the Touch Pad.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ConnectionScreen(),
                ),
              );
            },
            child: const Text('Connect Now'),
          ),
        ],
      ),
    );
  }
}
