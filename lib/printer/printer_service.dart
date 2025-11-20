import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';

class PrinterException implements Exception {
  final String message;
  PrinterException(this.message);

  @override
  String toString() => message;
}

/*
class PrinterService {
  /// Connect to printer
  Future<bool> connectToPrinter(String macPrinter) async {
    return await PrintBluetoothThermal.connect(macPrinterAddress: macPrinter);
  }

  Future<void> disconnect() async {
    await PrintBluetoothThermal.disconnect;
  }

  Future<bool> isConnected() async {
    return await PrintBluetoothThermal.connectionStatus;
  }

  Future<bool> ensureConnected(String macPrinter) async {
    bool connected = await isConnected();
    if (!connected) {
      return await connectToPrinter(macPrinter);
    }
    return true;
  }

  String padLine(String left, String right, int maxWidth) {
    int space = maxWidth - left.length - right.length;
    if (space < 1) space = 1;
    return left + " " * space + right;
  }

  List<String> wrapText(String text, int maxWidth) {
    List<String> lines = [];
    String current = "";
    for (var word in text.split(" ")) {
      if ((current + word).length > maxWidth) {
        lines.add(current.trim());
        current = "$word ";
      } else {
        current += "$word ";
      }
    }
    if (current.isNotEmpty) lines.add(current.trim());
    return lines;
  }

  /// =============================
  /// PRINT BOOKING TICKET WITH ESC/POS
  /// =============================
  Future<bool> printBooking(
    Map<String, dynamic> data, {
    String paperSize = "80mm",
    String? macAddress,
    bool autoDisconnect = true,
  }) async {
    if (macAddress != null) {
      bool ok = await ensureConnected(macAddress);
      if (!ok) throw PrinterException("⚠️ Failed to connect printer");
    } else {
      if (!await isConnected()) {
        throw PrinterException("⚠️ Printer not connected");
      }
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperSize == "80mm" ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );
    List<int> bytes = [];
    int maxWidth = paperSize == "80mm" ? 42 : 32;

    // === HEADER ===
    final companyName = data['companyName']?.toString() ?? 'Teman Pusri';
    bytes += generator.text(
      companyName,
      styles: PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size1,
      ),
    );
    // bytes += generator.hr();
    // fixed subtitle per request
    bytes += generator.text(
      "TIKET BOOKING",
      styles: PosStyles(align: PosAlign.center),
    );

    bytes += generator.hr();

    // === BOOKING INFO ===
    // Match the preview: Kode Booking is bold
    bytes += generator.text(
      padLine("Kode Booking:", data['code']?.toString() ?? '-', maxWidth),
      styles: PosStyles(bold: true),
    );

    // Other info fields
    final otherInfo = {
      "Lokasi Muat": data['warehouse'],
      "Jenis Pemuatan": data['type'],
      "Jenis Produk": data['product'],
      "Tonase": data['tonase'],
      "Prioritas": data['priority'],
    };

    otherInfo.forEach((label, value) {
      final valStr = value?.toString() ?? '-';
      bytes += generator.text(padLine("$label:", valStr, maxWidth));
    });

    bytes += generator.hr();

    // === EKSPEDITOR / VEHICLE / DRIVER ===
    final ekspeditor = data['expeditor_distributor'] ?? '';
    final noPolisi = data['vehicle_no_reg'] ?? '';
    final namaSopir = data['driver_name'] ?? '';
    final identityType = data['identity_type'] ?? '';
    final identityNumber = data['identity_number'] ?? '';

    if (ekspeditor.toString().isNotEmpty) {
      bytes += generator.text(
        padLine("Ekspeditor / Vendor:", ekspeditor.toString(), maxWidth),
      );
    }
    if (noPolisi.toString().isNotEmpty) {
      bytes += generator.text(
        padLine("No Polisi:", noPolisi.toString(), maxWidth),
      );
    }
    if (namaSopir.toString().isNotEmpty) {
      bytes += generator.text(
        padLine("Nama Sopir:", namaSopir.toString(), maxWidth),
      );
    }
    if (identityType.toString().isNotEmpty) {
      bytes += generator.text(
        padLine("Tipe Identitas:", identityType.toString(), maxWidth),
      );
    }
    if (identityNumber.toString().isNotEmpty) {
      bytes += generator.text(
        padLine("No Identitas:", identityNumber.toString(), maxWidth),
      );
    }

    bytes += generator.hr();

    // === QR CODE + WAKTU MASUK (centered) ===
    // Match preview: QR data is from 'code'
    final qrData = data['code']?.toString() ?? '';
    final tanggalMasuk = data['date']?.toString() ?? '';
    final jamMasuk = data['time']?.toString() ?? '';
    // Match preview: Format "Waktu Masuk : [date] | [time]"
    final waktuMasuk = "Waktu Masuk : $tanggalMasuk | $jamMasuk";

    if (qrData.isNotEmpty) {
      try {
        bytes += generator.qrcode(qrData, size: QRSize.size8);
      } catch (_) {} // Fail silently if QR generation is not supported
    }

    bytes += generator.feed(1);
    // Print "Waktu Masuk" under the QR code
    bytes += generator.text(
      waktuMasuk,
      styles: PosStyles(align: PosAlign.center),
    );

    bytes += generator.hr(ch: '=', linesAfter: 2);
    bytes += generator.feed(3);

    final result = await PrintBluetoothThermal.writeBytes(bytes);
    debugPrint("🖨️ Receipt Print result: $result");

    if (autoDisconnect) await disconnect();
    return result;
  }

  /// Import JSON file
  Future<Map<String, dynamic>?> importJsonFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ["json"],
      );
      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        String contents = await file.readAsString();
        return json.decode(contents);
      }
    } catch (e) {
      throw PrinterException("❌ Failed to import JSON: $e");
    }
    return null;
  }
}
*/

class PrinterService {
  /// Connect to printer
  Future<bool> connectToPrinter(String macPrinter) async {
    return await PrintBluetoothThermal.connect(macPrinterAddress: macPrinter);
  }

  Future<void> disconnect() async {
    await PrintBluetoothThermal.disconnect;
  }

  Future<bool> isConnected() async {
    return await PrintBluetoothThermal.connectionStatus;
  }

  Future<bool> ensureConnected(String macPrinter) async {
    bool connected = await isConnected();
    if (!connected) {
      return await connectToPrinter(macPrinter);
    }
    return true;
  }

  String formatEuro(num value) {
    String formatted = value.toStringAsFixed(2).replaceAll('.', ',');
    RegExp reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    formatted = formatted.replaceAllMapped(reg, (m) => '.');
    return "Eur $formatted";
  }

  String padLine(String left, String right, int maxWidth) {
    int space = maxWidth - left.length - right.length;
    if (space < 1) space = 1;
    return left + " " * space + right;
  }

  List<String> wrapText(String text, int maxWidth) {
    List<String> lines = [];
    String current = "";
    for (var word in text.split(" ")) {
      if ((current + word).length > maxWidth) {
        lines.add(current.trim());
        current = "$word ";
      } else {
        current += "$word ";
      }
    }
    if (current.isNotEmpty) lines.add(current.trim());
    return lines;
  }

  /// =============================
  /// PRINT RECEIPT WITH ESC/POS
  /// =============================
  Future<bool> printBooking(
    Map<String, dynamic> data, {
    String paperSize = "80mm",
    String? macAddress,
    bool autoDisconnect = true,
  }) async {
    if (macAddress != null) {
      bool ok = await ensureConnected(macAddress);
      if (!ok) throw PrinterException("⚠️ Failed to connect printer");
    } else {
      if (!await isConnected()) {
        throw PrinterException("⚠️ Printer not connected");
      }
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperSize == "80mm" ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );
    List<int> bytes = [];
    int maxWidth = paperSize == "80mm" ? 42 : 32;

    // === HEADER ===
    if (data['store_name'] != null) {
      bytes += generator.text(
        data['store_name'],
        styles: PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size1,
        ),
      );
    }
    if (data['store_address'] != null) {
      bytes += generator.text(
        data['store_address'],
        styles: PosStyles(align: PosAlign.center),
      );
    }
    bytes += generator.hr();

    // === INFO TRANSACTION ===
    final infoFields = {
      "Ref": data['ref'] ?? '-',
      "Date": data['date'] ?? '-',
      "Customer": data['customer'] ?? '-',
      "Table": data['table'] ?? "",
    };

    infoFields.forEach((label, value) {
      String line;

      if (label == "Table") {
        if ((value ?? "").trim().isEmpty) {
          // Take Away di kanan, kiri kosong
          line = padLine("", "Take Away", maxWidth);
        } else {
          // Table No: T12 di kiri
          line = padLine("Table No:", value.toString(), maxWidth);
        }
      } else {
        line = padLine("$label:", value.toString(), maxWidth);
      }

      bytes += generator.text(
        line,
        styles: PosStyles(height: PosTextSize.size1, width: PosTextSize.size1),
      );
    });

    bytes += generator.hr();

    // === ITEMS ===
    if (data['items'] != null) {
      for (var item in data['items']) {
        for (var line in wrapText(item['name'], maxWidth)) {
          bytes += generator.text(line);
        }
        int qty = item['qty'];
        num price = item['price'];
        num subtotal = qty * price;
        String line = padLine("$qty x $price", formatEuro(subtotal), maxWidth);
        bytes += generator.text(line);
      }
    }

    bytes += generator.hr();

    // === TOTAL ===
    bytes += generator.text(
      padLine("TOTAL:", formatEuro(data['total']), maxWidth),
      styles: PosStyles(bold: true),
    );

    // === PAY & DUE ===
    if (data['pay'] != null) {
      bytes += generator.text(
        padLine("PAY:", formatEuro(data['pay']), maxWidth),
      );
    }
    if (data['due'] != null) {
      bytes += generator.text(
        padLine("CHANGE:", formatEuro(data['due']), maxWidth),
        styles: PosStyles(bold: true),
      );
    }

    bytes += generator.hr(ch: '=', linesAfter: 1);
    bytes += generator.feed(2);

    final result = await PrintBluetoothThermal.writeBytes(bytes);
    debugPrint("🖨️ Receipt Print result: $result");

    if (autoDisconnect) await disconnect();
    return result;
  }

  /// =============================
  /// PRINT KITCHEN ORDER (FOOD ONLY)
  /// =============================
  Future<bool> printKitchenOrder(
    Map<String, dynamic> data, {
    String paperSize = "80mm",
    String? macAddress,
    bool autoDisconnect = true,
  }) async {
    if (macAddress != null) {
      bool ok = await ensureConnected(macAddress);
      if (!ok) throw PrinterException("⚠️ Failed to connect printer");
    } else {
      if (!await isConnected()) {
        throw PrinterException("⚠️ Printer not connected");
      }
    }

    final profile = await CapabilityProfile.load();
    final generator = Generator(
      paperSize == "80mm" ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );
    List<int> bytes = [];
    int maxWidth = paperSize == "80mm" ? 42 : 32;

    // === HEADER ===
    bytes += generator.text(
      "KITCHEN ORDER",
      styles: PosStyles(align: PosAlign.center, bold: true),
    );

    String table = (data['table'] ?? "").trim();
    bytes += generator.text(
      table.isEmpty ? "Take Away" : "Table No: $table",
      styles: PosStyles(align: PosAlign.center),
    );

    bytes += generator.hr();

    // === INFO TRANSACTION ===
    final infoFields = {"Date": data['date'], "Customer": data['customer']};
    infoFields.forEach((label, value) {
      if (value != null) {
        String line = padLine("$label:", value.toString(), maxWidth);
        bytes += generator.text(line);
      }
    });

    bytes += generator.hr();

    // === ITEMS ===
    for (var item in data['items']) {
      String name = item['name'];
      int qty = item['qty'];

      String qtyPrefix = "$qty x ";
      var wrapped = wrapText(name, maxWidth - qtyPrefix.length);

      for (int i = 0; i < wrapped.length; i++) {
        String line;
        if (i == 0) {
          line = "$qtyPrefix${wrapped[i]}";
        } else {
          line = " " * qtyPrefix.length + wrapped[i];
        }

        bytes += generator.text(
          line,
          styles: PosStyles(
            bold: true,
            height: PosTextSize.size1,
            width: PosTextSize.size1,
          ),
        );
      }
    }

    bytes += generator.hr(ch: '-', linesAfter: 1);
    bytes += generator.feed(2);

    final result = await PrintBluetoothThermal.writeBytes(bytes);
    debugPrint("🖨️ Kitchen Print result: $result");

    if (autoDisconnect) await disconnect();
    return result;
  }

  /// Import JSON file
  Future<Map<String, dynamic>?> importJsonFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ["json"],
      );
      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        String contents = await file.readAsString();
        return json.decode(contents);
      }
    } catch (e) {
      throw PrinterException("❌ Failed to import JSON: $e");
    }
    return null;
  }
}
