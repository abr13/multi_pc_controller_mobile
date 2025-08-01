#!/usr/bin/env python3
"""
Test script for Windows Agent
This script sends test commands to verify the Windows agent is working correctly.
"""

import socket
import time
import sys

def send_command(host, port, command):
    """Send a command to the Windows agent"""
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            s.connect((host, port))
            print(f"📤 Sending: {command}")
            s.send(f"{command}\n".encode('utf-8'))
            time.sleep(0.1)  # Small delay to ensure command is processed
            print(f"✅ Command sent successfully")
    except Exception as e:
        print(f"❌ Error sending command '{command}': {e}")

def test_mouse_movement(host, port):
    """Test mouse movement commands"""
    print("\n🖱️ Testing Mouse Movement...")
    
    # Test basic movement
    send_command(host, port, "MOVE:10,10")
    time.sleep(0.5)
    send_command(host, port, "MOVE:-10,-10")
    time.sleep(0.5)
    
    # Test diagonal movement
    send_command(host, port, "MOVE:20,-20")
    time.sleep(0.5)
    send_command(host, port, "MOVE:-20,20")
    time.sleep(0.5)

def test_mouse_clicks(host, port):
    """Test mouse click commands"""
    print("\n🖱️ Testing Mouse Clicks...")
    
    send_command(host, port, "LEFT_CLICK")
    time.sleep(0.5)
    send_command(host, port, "RIGHT_CLICK")
    time.sleep(0.5)

def test_scroll(host, port):
    """Test scroll commands"""
    print("\n🖱️ Testing Scroll...")
    
    send_command(host, port, "SCROLL:3")
    time.sleep(0.5)
    send_command(host, port, "SCROLL:-3")
    time.sleep(0.5)

def test_keyboard(host, port):
    """Test keyboard commands"""
    print("\n⌨️ Testing Keyboard...")
    
    # Test basic keys
    send_command(host, port, "KEY:SPACE")
    time.sleep(0.5)
    send_command(host, port, "KEY:ENTER")
    time.sleep(0.5)
    
    # Test function keys
    send_command(host, port, "KEY:F1")
    time.sleep(0.5)
    
    # Test key combinations
    send_command(host, port, "KEY:CTRL+C")
    time.sleep(0.5)
    send_command(host, port, "KEY:ALT+TAB")
    time.sleep(0.5)

def main():
    """Main test function"""
    host = "localhost"
    port = 4040
    
    if len(sys.argv) > 1:
        host = sys.argv[1]
    if len(sys.argv) > 2:
        port = int(sys.argv[2])
    
    print(f"🚀 Testing Windows Agent at {host}:{port}")
    print("Make sure the Windows agent is running and listening on the specified port.")
    print("Press Enter to start testing...")
    input()
    
    try:
        # Test all functionality
        test_mouse_movement(host, port)
        test_mouse_clicks(host, port)
        test_scroll(host, port)
        test_keyboard(host, port)
        
        print("\n✅ All tests completed!")
        print("Check if the mouse cursor moved, clicks were registered, and keyboard input was received.")
        
    except KeyboardInterrupt:
        print("\n⏹️ Testing interrupted by user")
    except Exception as e:
        print(f"\n❌ Test failed: {e}")

if __name__ == "__main__":
    main() 