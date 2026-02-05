import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'thermal_bt_printer_method_channel.dart';

abstract class ThermalBtPrinterPlatform extends PlatformInterface {
  /// Constructs a ThermalBtPrinterPlatform.
  ThermalBtPrinterPlatform() : super(token: _token);

  static final Object _token = Object();

  static ThermalBtPrinterPlatform _instance = MethodChannelThermalBtPrinter();

  /// The default instance of [ThermalBtPrinterPlatform] to use.
  ///
  /// Defaults to [MethodChannelThermalBtPrinter].
  static ThermalBtPrinterPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ThermalBtPrinterPlatform] when
  /// they register themselves.
  static set instance(ThermalBtPrinterPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
