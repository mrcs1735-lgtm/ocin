import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Membaca kemiringan perangkat dari sensor akselerometer native
/// (MethodChannel `com.melfa.app_melfa/parallax`) untuk efek parallax.
/// Nilai sensor dihaluskan lagi di sisi Dart pada 60fps agar gerakan
/// latar dan maskot terasa lembut. Di lingkungan tanpa sensor/plugin
/// (mis. widget test) nilainya tetap nol.
class MotionService {
  MotionService._() {
    _channel.setMethodCallHandler(_onCall);
  }

  static final MotionService instance = MotionService._();

  static const _channel = MethodChannel('com.melfa.app_melfa/parallax');
  static const _maxTilt = 6.0;

  /// Nilai ternormalisasi -1..1 untuk sumbu X (kiri-kanan) dan Y (depan-belakang).
  final ValueNotifier<Offset> tilt = ValueNotifier(Offset.zero);

  Offset _target = Offset.zero;
  Timer? _smoother;

  Future<dynamic> _onCall(MethodCall call) async {
    if (call.method != 'tilt') return null;
    final args = call.arguments;
    if (args is! List || args.length < 3) return null;
    final x = (args[0] as num).toDouble();
    final z = (args[2] as num).toDouble();
    _target = Offset(
      (-x / _maxTilt).clamp(-1.0, 1.0),
      (z / _maxTilt).clamp(-1.0, 1.0),
    );
    _smoother ??= Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _tick(),
    );
    return null;
  }

  void _tick() {
    final current = tilt.value;
    final next = Offset(
      current.dx + (_target.dx - current.dx) * 0.16,
      current.dy + (_target.dy - current.dy) * 0.16,
    );
    if ((_target - next).distance < 0.0015) {
      _smoother?.cancel();
      _smoother = null;
      if ((_target - tilt.value).distance > 0.0005) {
        tilt.value = _target;
      }
      return;
    }
    if ((next - current).distance > 0.00002) {
      tilt.value = next;
    }
  }

  Future<void> start() async {
    try {
      await _channel.invokeMethod<void>('start');
    } catch (_) {
      // Sensor tidak tersedia (mis. test/desktop): abaikan.
    }
  }

  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {
      // Abaikan bila platform tidak mendukung.
    }
    _smoother?.cancel();
    _smoother = null;
    _target = Offset.zero;
    tilt.value = Offset.zero;
  }
}
