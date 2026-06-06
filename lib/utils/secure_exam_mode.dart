import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// App security: block screenshots via native Android FLAG_SECURE,
/// keep screen on during exam flow.
class SecureExamMode {
  SecureExamMode._();

  static const _channel = MethodChannel('com.example.modc_project/secure');

  static bool _screenshotBlocked = false;
  static bool _keepScreenOn = false;

  /// Block screenshots for the entire app (login + exam + result).
  static Future<void> enableScreenshotProtection() async {
    if (_screenshotBlocked) return;

    try {
      await _channel.invokeMethod<void>('enableScreenshotBlock');
    } on PlatformException {
      // Native channel unavailable on some platforms.
    }

    _screenshotBlocked = true;
  }

  /// Re-apply protection after app resume (system may clear flags).
  static Future<void> reapplyProtection() async {
    if (!_screenshotBlocked) return;

    try {
      await _channel.invokeMethod<void>('enableScreenshotBlock');
    } on PlatformException {
      // Ignore.
    }

    if (_keepScreenOn) {
      await WakelockPlus.enable();
      try {
        await _channel.invokeMethod<void>('enableKeepScreenOn');
      } on PlatformException {
        // Ignore.
      }
    }
  }

  /// Keep screen awake during exam (waiting + answering + submitting).
  static Future<void> enableKeepScreenOn() async {
    if (_keepScreenOn) return;

    await WakelockPlus.enable();
    try {
      await _channel.invokeMethod<void>('enableKeepScreenOn');
    } on PlatformException {
      // Wakelock still active.
    }

    _keepScreenOn = true;
  }

  static Future<void> disableKeepScreenOn() async {
    if (!_keepScreenOn) return;

    await WakelockPlus.disable();
    try {
      await _channel.invokeMethod<void>('disableKeepScreenOn');
    } on PlatformException {
      // Ignore.
    }

    _keepScreenOn = false;
  }

  /// Full exam security: screenshot block + screen always on.
  static Future<void> enableExamMode() async {
    await enableScreenshotProtection();
    await enableKeepScreenOn();
  }

  /// End exam screen-on only; screenshots stay blocked for the whole app.
  static Future<void> disableExamMode() async {
    await disableKeepScreenOn();
  }
}
