// models/app_settings.dart
import 'package:shared_preferences/shared_preferences.dart';

class MouseSettings {
  final double sensitivity;
  final bool multiTouch;
  final bool showGrid;
  final bool animations;

  const MouseSettings({
    required this.sensitivity,
    required this.multiTouch,
    required this.showGrid,
    required this.animations,
  });

  MouseSettings copyWith({
    double? sensitivity,
    bool? multiTouch,
    bool? showGrid,
    bool? animations,
  }) {
    return MouseSettings(
      sensitivity: sensitivity ?? this.sensitivity,
      multiTouch: multiTouch ?? this.multiTouch,
      showGrid: showGrid ?? this.showGrid,
      animations: animations ?? this.animations,
    );
  }
}

class ConnectionSettings {
  final bool autoConnect;
  final int timeout;

  const ConnectionSettings({required this.autoConnect, required this.timeout});

  ConnectionSettings copyWith({bool? autoConnect, int? timeout}) {
    return ConnectionSettings(
      autoConnect: autoConnect ?? this.autoConnect,
      timeout: timeout ?? this.timeout,
    );
  }
}

class FeedbackSettings {
  final bool hapticFeedback;

  const FeedbackSettings({required this.hapticFeedback});

  FeedbackSettings copyWith({bool? hapticFeedback, bool? soundEffects}) {
    return FeedbackSettings(
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
    );
  }
}

//not in use
class LoggingSettings {
  final bool enabled;
  final String level;

  const LoggingSettings({required this.enabled, required this.level});

  LoggingSettings copyWith({bool? enabled, String? level}) {
    return LoggingSettings(
      enabled: enabled ?? this.enabled,
      level: level ?? this.level,
    );
  }
}

class AppSettings {
  final MouseSettings mouse;
  final ConnectionSettings connection;
  final FeedbackSettings feedback;
  final LoggingSettings logging;

  const AppSettings({
    required this.mouse,
    required this.connection,
    required this.feedback,
    required this.logging,
  });

  AppSettings copyWith({
    MouseSettings? mouse,
    ConnectionSettings? connection,
    FeedbackSettings? feedback,
    LoggingSettings? logging,
  }) {
    return AppSettings(
      mouse: mouse ?? this.mouse,
      connection: connection ?? this.connection,
      feedback: feedback ?? this.feedback,
      logging: logging ?? this.logging,
    );
  }

  factory AppSettings.defaults() {
    return AppSettings(
      mouse: MouseSettings(
        sensitivity: 1.0,
        multiTouch: true,
        showGrid: true,
        animations: true,
      ),
      connection: ConnectionSettings(autoConnect: false, timeout: 30),
      feedback: FeedbackSettings(hapticFeedback: true),
      logging: LoggingSettings(enabled: true, level: 'INFO'),
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('mouse_sensitivity', mouse.sensitivity);
    await prefs.setBool('mouse_multiTouch', mouse.multiTouch);
    await prefs.setBool('mouse_showGrid', mouse.showGrid);
    await prefs.setBool('mouse_animations', mouse.animations);

    await prefs.setBool('connection_autoConnect', connection.autoConnect);
    await prefs.setInt('connection_timeout', connection.timeout);

    await prefs.setBool('feedback_hapticFeedback', feedback.hapticFeedback);

    await prefs.setBool('logging_enabled', logging.enabled);
    await prefs.setString('logging_level', logging.level);
  }

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      mouse: MouseSettings(
        sensitivity: prefs.getDouble('mouse_sensitivity') ?? 1.0,
        multiTouch: prefs.getBool('mouse_multiTouch') ?? true,
        showGrid: prefs.getBool('mouse_showGrid') ?? true,
        animations: prefs.getBool('mouse_animations') ?? true,
      ),
      feedback: FeedbackSettings(
        hapticFeedback: prefs.getBool('feedback_hapticFeedback') ?? true,
      ),
      connection: ConnectionSettings(
        autoConnect: prefs.getBool('connection_autoConnect') ?? false,
        timeout: prefs.getInt('connection_timeout') ?? 30,
      ),
      logging: LoggingSettings(
        enabled: prefs.getBool('logging_enabled') ?? true,
        level: prefs.getString('logging_level') ?? 'INFO',
      ),
    );
  }
}
