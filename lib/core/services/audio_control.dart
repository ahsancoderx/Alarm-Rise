import 'package:flutter/services.dart';

class AudioControl {
  static const _channel = MethodChannel('risequest/audio');

  static void Function()? _onVolumeKey;

  /// Volume up/down dabane par callback chalta hai. Band karne ke liye null do.
  static void listenVolumeKeys(void Function()? onKey) {
    _onVolumeKey = onKey;
    _channel.setMethodCallHandler(onKey == null
        ? null
        : (call) async {
            if (call.method == 'volumeKey') _onVolumeKey?.call();
            return null;
          });
  }

  /// 0.0 = mute, 1.0 = full. Vibration par asar nahi parta.
  static Future<bool> setAlarmVolume(double volume) async {
    try {
      return await _channel
              .invokeMethod<bool>('setAlarmVolume', {'volume': volume}) ??
          false;
    } catch (_) {
      return false;
    }
  }
}