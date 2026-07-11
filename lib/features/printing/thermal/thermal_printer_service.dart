import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../../domain/pdf/invoice_render_model.dart';
import 'thermal_receipt_builder.dart';

class BluetoothPrinterInfo {
  const BluetoothPrinterInfo({required this.name, required this.macAddress});
  final String name;
  final String macAddress;
}

/// Thin wrapper over `print_bluetooth_thermal`. Android-only; every method
/// is safe to call on other platforms and simply reports no printers /
/// failure rather than throwing, since desktop/web builds exist only for UI
/// iteration in this project.
class ThermalPrinterService {
  ThermalPrinterService._();

  static Future<List<BluetoothPrinterInfo>> pairedPrinters() async {
    try {
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return [
        for (final d in devices)
          BluetoothPrinterInfo(name: d.name, macAddress: d.macAdress),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> connect(String macAddress) async {
    try {
      return await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
    } catch (_) {
      return false;
    }
  }

  static Future<void> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } catch (_) {
      // best-effort
    }
  }

  static Future<bool> printReceipt(
    InvoiceRenderModel model, {
    required int paperWidthMm,
  }) async {
    try {
      final profile = await CapabilityProfile.load();
      final generator = Generator(
        paperWidthMm >= 80 ? PaperSize.mm80 : PaperSize.mm58,
        profile,
      );
      final bytes = ThermalReceiptBuilder.build(generator, model);
      return await PrintBluetoothThermal.writeBytes(bytes);
    } catch (_) {
      return false;
    }
  }
}
