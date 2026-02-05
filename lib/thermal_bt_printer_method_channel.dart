import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'thermal_bt_printer_platform_interface.dart';

/// An implementation of [ThermalBtPrinterPlatform] that uses method channels.
class MethodChannelThermalBtPrinter extends ThermalBtPrinterPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('thermal_bt_printer');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
