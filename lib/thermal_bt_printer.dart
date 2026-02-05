
import 'thermal_bt_printer_platform_interface.dart';

class ThermalBtPrinter {
  Future<String?> getPlatformVersion() {
    return ThermalBtPrinterPlatform.instance.getPlatformVersion();
  }
}
