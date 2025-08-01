import 'package:flutter/material.dart';

class KeyboardController extends StatelessWidget {
  final void Function(String key) onKeyPress;
  final void Function(String key) onKeyRelease;

  const KeyboardController({
    super.key,
    required this.onKeyPress,
    required this.onKeyRelease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keyboard Controls',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          // Function keys F1-F4
          _buildRow([
            _KeyData('F1', 'F1'),
            _KeyData('F2', 'F2'),
            _KeyData('F3', 'F3'),
            _KeyData('F4', 'F4'),
          ]),

          const SizedBox(height: 8),

          // Media keys
          _buildRow([
            _KeyData('⏮', 'MEDIA_PREVIOUS'),
            _KeyData('⏯', 'MEDIA_PLAY_PAUSE'),
            _KeyData('⏭', 'MEDIA_NEXT'),
            _KeyData('🔊', 'VOLUME_UP'),
            _KeyData('🔉', 'VOLUME_DOWN'),
            _KeyData('🔇', 'VOLUME_MUTE'),
          ]),

          const SizedBox(height: 8),

          // Common shortcuts
          _buildRow([
            _KeyData('Ctrl+C', 'CTRL+C'),
            _KeyData('Ctrl+V', 'CTRL+V'),
            _KeyData('Ctrl+Z', 'CTRL+Z'),
            _KeyData('Ctrl+A', 'CTRL+A'),
          ]),

          const SizedBox(height: 8),

          // System & Navigation keys
          _buildRow([
            _KeyData('Win', 'WIN'),
            _KeyData('Alt+Tab', 'ALT+TAB'),
            _KeyData('PrtSc', 'PRINT_SCREEN'),
            _KeyData('Esc', 'ESCAPE'),
          ]),

          const SizedBox(height: 8),

          // Arrow keys
          _buildRow([
            _KeyData('⬅', 'LEFT_ARROW'),
            _KeyData('⬆', 'UP_ARROW'),
            _KeyData('⬇', 'DOWN_ARROW'),
            _KeyData('➡', 'RIGHT_ARROW'),
          ]),

          const SizedBox(height: 8),

          // Power / Lock keys
          _buildRow([
            _KeyData('Enter', 'ENTER'),
            _KeyData('Tab', 'TAB'),
          ]),
        ],
      ),
    );
  }

  Widget _buildRow(List<_KeyData> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((keyData) {
        return _buildKeyButton(label: keyData.label, keyCode: keyData.keyCode);
      }).toList(),
    );
  }

  Widget _buildKeyButton({required String label, required String keyCode}) {
    return GestureDetector(
      onTapDown: (_) => onKeyPress(keyCode),
      onTapUp: (_) => onKeyRelease(keyCode),
      onTapCancel: () => onKeyRelease(keyCode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _KeyData {
  final String label;
  final String keyCode;

  _KeyData(this.label, this.keyCode);
}
