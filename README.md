# Multi PC Controller Mobile

A Flutter application that transforms your mobile device into a powerful PC controller with advanced touch pad functionality, keyboard controls, and real-time network communication.

## 🚀 Features

### Core Functionality
- **PC Connection**: Connect to any PC on your network via TCP/IP
- **Real-time Control**: Send mouse movements, clicks, scroll, and keyboard commands
- **Network Communication**: Robust TCP client with automatic connection management

### Enhanced Touch Pad
- **Multi-touch Support**: Advanced gesture recognition for precise control
- **Sensitivity Control**: Adjustable mouse sensitivity (0.5x to 3.0x)
- **Visual Feedback**: Real-time cursor visualization with animations
- **Gesture Recognition**: 
  - Single finger: Mouse movement and clicks
  - Two fingers: Scroll wheel simulation
  - Pinch gestures: Zoom functionality
- **Multiple Modes**: Mouse, Touch, and Precision modes for different use cases

### Keyboard Controller
- **Function Keys**: F1-F12, media controls, system keys
- **Common Shortcuts**: Ctrl+C, Ctrl+V, Ctrl+Z, Ctrl+A
- **System Controls**: Win key, Alt+Tab, Print Screen, Escape
- **Visual Feedback**: Button press animations and haptic feedback

### User Interface
- **Modern Design**: Clean, intuitive interface with gradient backgrounds
- **Connection Status**: Real-time connection indicator
- **Settings Panel**: Adjustable sensitivity, multi-touch toggle, grid display
- **Quick Actions**: Easy access to common functions

## 📱 Screenshots

### Main Connection Screen
- IP address input with default value (192.168.1.16:4040)
- Connection status indicator (green for connected, red for disconnected)
- "Open Touch Pad" button to access advanced controls
- Legacy cursor control for basic testing

### Touch Pad Screen
- Full-screen touch pad with visual cursor
- Mode selector (Mouse, Touch, Precision)
- Sensitivity slider and quick action buttons
- Integrated keyboard controller
- Settings panel with customization options

## 🛠️ Technical Architecture

### Project Structure
```
lib/
├── core/
│   ├── logger/          # Application logging
│   └── network/         # TCP client implementation
├── features/
│   └── connect/
│       ├── bloc/        # State management (BLoC pattern)
│       └── presentation/
│           ├── components/
│           │   ├── enhanced_touch_pad.dart
│           │   ├── multi_touch_gesture_detector.dart
│           │   ├── keyboard_controller.dart
│           │   └── cusrsor_canvas.dart (legacy)
│           ├── connect_screen.dart
│           └── touch_pad_screen.dart
└── main.dart
```

### State Management
- **BLoC Pattern**: Clean separation of business logic and UI
- **Events**: ConnectToPc, SendMouseMove, SendLeftClick, SendRightClick, SendScroll, SendKey
- **States**: ConnectInitial, ConnectLoading, ConnectSuccess, ConnectFailure

### Network Protocol
The app communicates with the PC server using simple text commands:
- `MOVE:dx,dy` - Relative mouse movement
- `LEFT_CLICK` - Left mouse button click
- `RIGHT_CLICK` - Right mouse button click
- `SCROLL:delta` - Scroll wheel movement
- `KEY:keyname` - Keyboard key press

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable version)
- Android Studio / VS Code
- Android device or emulator
- PC server application running on target machine

### Installation
1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd multi_pc_controller_mobile
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the application:
   ```bash
   flutter run
   ```

### Usage
1. **Connect to PC**:
   - Enter the IP address of your PC (default: 192.168.1.16)
   - Tap "Connect" to establish connection
   - Verify connection status indicator

2. **Use Touch Pad**:
   - Tap "Open Touch Pad" to access advanced controls
   - Use single finger for mouse movement and clicks
   - Use two fingers for scrolling
   - Adjust sensitivity using the slider

3. **Keyboard Controls**:
   - Use the virtual keyboard for common keys and shortcuts
   - Function keys, media controls, and system keys available

## 🔧 Configuration

### Sensitivity Settings
- **Mouse Mode**: Standard sensitivity (1.0x)
- **Touch Mode**: Higher sensitivity (1.5x) for touch-friendly control
- **Precision Mode**: Lower sensitivity (0.7x) for precise movements

### Multi-touch Options
- Enable/disable multi-touch gestures
- Adjust scroll sensitivity
- Configure zoom behavior

### Visual Options
- Show/hide grid overlay
- Customize cursor appearance
- Adjust animation speeds

## 📋 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^8.1.3
  cupertino_icons: ^1.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0
```

## 🔍 Troubleshooting

### Connection Issues
- Verify PC server is running on the correct port (4040)
- Check firewall settings on both devices
- Ensure both devices are on the same network
- Try using IP address instead of hostname

### Touch Pad Issues
- Restart the app if gestures become unresponsive
- Adjust sensitivity if movements are too fast/slow
- Check multi-touch settings if scroll doesn't work

### Performance Issues
- Close other apps to free up memory
- Reduce animation complexity in settings
- Restart the app if it becomes sluggish

## 🚧 Future Enhancements

### Planned Features
- **Custom Key Mapping**: User-defined keyboard shortcuts
- **Gesture Profiles**: Save and load custom gesture configurations
- **Connection History**: Remember previously connected devices
- **Battery Optimization**: Power-saving modes for extended use
- **Dark Theme**: Alternative UI theme option
- **Voice Commands**: Voice-activated controls
- **File Transfer**: Basic file sharing capabilities

### Technical Improvements
- **WebSocket Support**: Real-time bidirectional communication
- **Encryption**: Secure connection with SSL/TLS
- **Multi-device Support**: Control multiple PCs simultaneously
- **Offline Mode**: Local gesture recording and playback

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📞 Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section above
- Review the detailed documentation in `TOUCH_PAD_FEATURES.md`

---

**Note**: This application requires a compatible PC server application to be running on the target machine. The server should listen for TCP connections on the specified port and handle the command protocol described above.
