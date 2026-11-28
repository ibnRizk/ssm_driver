import 'package:flutter/services.dart';

import '../../utils/log_utils.dart';

/// Whether the native Google Maps SDK got an API key at launch.
///
/// Without one, iOS throws (crashes the app) the moment a map view is
/// created, so map widgets must check this and show a placeholder instead.
abstract class MapsAvailability {
  bool get isAvailable;
}

/// Asks the host app once (`ssm_driver/maps` → `isConfigured`, see
/// AppDelegate.swift / MainActivity.kt) and keeps the answer: the key can't
/// change while the app runs.
class NativeMapsAvailability implements MapsAvailability {
  static const MethodChannel defaultChannel = MethodChannel('ssm_driver/maps');

  @override
  final bool isAvailable;

  const NativeMapsAvailability(this.isAvailable);

  /// Never throws: any doubt (no handler, platform error, null) means "no
  /// map", which degrades to a placeholder rather than a crash.
  static Future<NativeMapsAvailability> load({
    MethodChannel channel = defaultChannel,
  }) async {
    bool configured = false;
    try {
      configured = await channel.invokeMethod<bool>('isConfigured') ?? false;
    } on Exception catch (e) {
      Log.w('Maps availability check failed: $e');
    }
    if (!configured) {
      Log.w('Google Maps API key missing — maps show a placeholder.');
    }
    return NativeMapsAvailability(configured);
  }
}
