import 'package:flutter_test/flutter_test.dart';
import 'package:thermal_bt_printer/thermal_bt_printer.dart';
import 'package:thermal_bt_printer/thermal_bt_printer_platform_interface.dart';
import 'package:thermal_bt_printer/thermal_bt_printer_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockThermalBtPrinterPlatform
    with MockPlatformInterfaceMixin
    implements ThermalBtPrinterPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final ThermalBtPrinterPlatform initialPlatform = ThermalBtPrinterPlatform.instance;

  test('$MethodChannelThermalBtPrinter is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelThermalBtPrinter>());
  });

  test('getPlatformVersion', () async {
    ThermalBtPrinter thermalBtPrinterPlugin = ThermalBtPrinter();
    MockThermalBtPrinterPlatform fakePlatform = MockThermalBtPrinterPlatform();
    ThermalBtPrinterPlatform.instance = fakePlatform;

    expect(await thermalBtPrinterPlugin.getPlatformVersion(), '42');
  });
}
