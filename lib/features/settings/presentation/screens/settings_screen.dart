import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/model/settings_model.dart';
import '../../../connect/bloc/connect_bloc.dart';
import '../../../connect/bloc/connect_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;

  final List<String> _modes = ['Mouse', 'Touch', 'Precision'];
  final List<String> _logLevels = ['DEBUG', 'INFO', 'WARNING', 'ERROR'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final loaded = await AppSettings.load();
    setState(() {
      _settings = loaded;
    });
  }

  Future<void> _saveSettings() async {
    await _settings.save();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Settings saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _resetToDefaults() async {
    setState(() {
      _settings = AppSettings.defaults();
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔄 Settings reset to defaults'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectBloc, ConnectState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            backgroundColor: Colors.purple.shade700,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.save),
                onPressed: _saveSettings,
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSettingsSection(
                title: 'Mouse Settings',
                icon: Icons.mouse,
                color: Colors.blue,
                children: [
                  _buildSliderSetting(
                    title: 'Sensitivity',
                    subtitle: 'Mouse movement multiplier',
                    value: _settings.mouse.sensitivity,
                    min: 1,
                    max: 20.0,
                    divisions: 20,
                    valueText:
                        '${_settings.mouse.sensitivity.toStringAsFixed(1)}x',
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          mouse: _settings.mouse.copyWith(sensitivity: val),
                        );
                      });
                    },
                  ),
                  _buildSwitchSetting(
                    title: 'Multi-touch',
                    subtitle: 'Enable two-finger gestures',
                    value: _settings.mouse.multiTouch,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          mouse: _settings.mouse.copyWith(multiTouch: val),
                        );
                      });
                    },
                  ),
                  _buildSwitchSetting(
                    title: 'Show Grid',
                    subtitle: 'Overlay a grid on the touchpad',
                    value: _settings.mouse.showGrid,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          mouse: _settings.mouse.copyWith(showGrid: val),
                        );
                      });
                    },
                  ),
                  _buildSwitchSetting(
                    title: 'Animations',
                    subtitle: 'Enable visual effects',
                    value: _settings.mouse.animations,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          mouse: _settings.mouse.copyWith(animations: val),
                        );
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSettingsSection(
                title: 'Connection Settings',
                icon: Icons.wifi,
                color: Colors.green,
                children: [
                  _buildSwitchSetting(
                    title: 'Auto-connect',
                    subtitle: 'Connect to last PC automatically',
                    value: _settings.connection.autoConnect,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          connection: _settings.connection.copyWith(
                            autoConnect: val,
                          ),
                        );
                      });
                    },
                  ),
                  _buildSliderSetting(
                    title: 'Timeout',
                    subtitle: 'Connection timeout in seconds',
                    value: _settings.connection.timeout.toDouble(),
                    min: 10,
                    max: 60,
                    divisions: 10,
                    valueText: '${_settings.connection.timeout}s',
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          connection: _settings.connection.copyWith(
                            timeout: val.toInt(),
                          ),
                        );
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSettingsSection(
                title: 'Feedback & Effects',
                icon: Icons.vibration,
                color: Colors.orange,
                children: [
                  _buildSwitchSetting(
                    title: 'Haptic Feedback',
                    subtitle: 'Vibrate on interaction',
                    value: _settings.feedback.hapticFeedback,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          feedback: _settings.feedback.copyWith(
                            hapticFeedback: val,
                          ),
                        );
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildSettingsSection(
                title: 'Logging',
                icon: Icons.bug_report,
                color: Colors.red,
                children: [
                  _buildSwitchSetting(
                    title: 'Enable Logging',
                    subtitle: 'Log app activity',
                    value: _settings.logging.enabled,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          logging: _settings.logging.copyWith(enabled: val),
                        );
                      });
                    },
                  ),
                  _buildDropdownSetting(
                    title: 'Log Level',
                    subtitle: 'Minimum log level',
                    value: _settings.logging.level,
                    items: _logLevels,
                    onChanged: (val) {
                      setState(() {
                        _settings = _settings.copyWith(
                          logging: _settings.logging.copyWith(level: val!),
                        );
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              _buildActionButtons(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSettingsSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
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
          // Section header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),

          // Section content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderSetting({
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required String valueText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                valueText,
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDropdownSetting({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
        ),
        Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSwitchSetting({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: Colors.blue,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _resetToDefaults,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Reset to Defaults'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save Settings'),
          ),
        ),
      ],
    );
  }
}
