import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pprint/constans.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'printer_service.dart';
import 'sample_data.dart';
import 'widgets/printer_preview.dart';

class PrinterPage extends StatefulWidget {
  final Map<String, dynamic>? dataFromLink;

  const PrinterPage({super.key, this.dataFromLink});

  @override
  State<PrinterPage> createState() => _PrinterPageState();
}

class _PrinterPageState extends State<PrinterPage>
    with SingleTickerProviderStateMixin {
  final PrinterService printerService = PrinterService();
  List<BluetoothInfo> devices = [];
  BluetoothInfo? selectedDevice;
  String selectedPaperSize = "58mm";
  Map<String, dynamic>? data;

  bool _isRefreshing = false;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    data = widget.dataFromLink;
    debugPrint("📝 Initial data from link: ${data ?? 'No data'}");

    checkPermissions().then((granted) {
      if (granted) scanDevices();
    });
  }

  // ======= UPDATE DATA =======
  void updateData(Map<String, dynamic>? newData) {
    if (!mounted) return;
    setState(() {
      data = newData;
    });
  }

  // ======= PERMISSIONS & SCAN =======
  Future<bool> checkPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
      Permission.storage,
    ].request();

    // Handle the case where a permission is permanently denied.
    if (statuses.values.any((status) => status.isPermanentlyDenied)) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Permissions Required"),
            content: const Text(
              "This app requires certain permissions to function. Please enable them in the app settings.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  openAppSettings();
                  Navigator.pop(context);
                },
                child: const Text("Open Settings"),
              ),
            ],
          ),
        );
      }
    }

    // Check if critical permissions for scanning are granted.
    return statuses[Permission.bluetoothScan]!.isGranted &&
        statuses[Permission.bluetoothConnect]!.isGranted &&
        statuses[Permission.locationWhenInUse]!.isGranted;
  }

  Future<void> scanDevices({bool showSuccessMessage = false}) async {
    setState(() => _isRefreshing = true);
    final bluetoothOn = await PrintBluetoothThermal.bluetoothEnabled;

    if (!bluetoothOn) {
      if (!mounted) return;
      _showEnableBluetoothDialog();
      setState(() => _isRefreshing = false);
      return;
    }

    final result = await PrintBluetoothThermal.pairedBluetooths;
    if (mounted) {
      setState(() {
        devices = result;
        if (!devices.contains(selectedDevice)) selectedDevice = null;
        _isRefreshing = false;
      });
      if (showSuccessMessage && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Scanned printers successfully")),
        );
      }
    }
  }

  void _showEnableBluetoothDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Bluetooth Disabled"),
        content: const Text("Please enable Bluetooth to scan printers."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  // ======= PRINT METHODS =======
  void printReceipt() async {
    if (selectedDevice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("⚠️ Please select a printer first!"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    if (data == null || _isPrinting) return;
    setState(() => _isPrinting = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("🖨️ Printing booking ticket...")),
    );
    try {
      await printerService.printBooking(
        data!,
        paperSize: selectedPaperSize,
        macAddress: selectedDevice!.macAdress,
      );
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  // ======= JSON & SAMPLE DATA =======
  Future<void> importJson() async {
    final imported = await printerService.importJsonFile();
    if (imported != null) updateData(imported);
  }

  void loadSampleData() {
    updateData(sampleJson);
  }

  void clearData() {
    updateData(null);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("🗑️ Preview data cleared."),
          backgroundColor: Colors.blueGrey,
        ),
      );
    }
  }

  // ======= UI BUILDERS =======
  Widget buildDropdownPrinter() => DropdownButtonFormField<BluetoothInfo>(
    decoration: InputDecoration(
      labelText: "Select Printer",
      prefixIcon: const Icon(Icons.print, color: Colors.blue),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    value: devices.contains(selectedDevice) ? selectedDevice : null,
    isExpanded: true,
    items: devices
        .map(
          (d) => DropdownMenuItem(
            value: d,
            child: Text("${d.name} (${d.macAdress})"),
          ),
        )
        .toList(),
    onChanged: (d) => setState(() => selectedDevice = d),
  );

  Widget buildDropdownPaperSize() => DropdownButtonFormField<String>(
    decoration: InputDecoration(
      labelText: "Paper Size",
      prefixIcon: const Icon(Icons.sticky_note_2, color: Colors.green),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    value: selectedPaperSize,
    isExpanded: true,
    items: [
      "58mm",
      "80mm",
    ].map((size) => DropdownMenuItem(value: size, child: Text(size))).toList(),
    onChanged: (size) => setState(() => selectedPaperSize = size!),
  );

  Widget buildTopCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildDropdownPrinter(),
            const SizedBox(height: 12),
            buildDropdownPaperSize(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: importJson,
                    style: ElevatedButton.styleFrom(
                      iconColor: AppColors.kPrimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.file_upload),
                    label: const Text(
                      "Import JSON",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: loadSampleData,
                    style: ElevatedButton.styleFrom(
                      iconColor: AppColors.kPrimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.receipt_long),
                    label: const Text(
                      "Sample Data",
                      style: TextStyle(color: Colors.black),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildCardContent({required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          "Printer Pusri",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.kPrimaryColor,
        actions: [
          if (data != null)
            IconButton(
              icon: const Icon(Icons.clear_all, color: Colors.white),
              tooltip: "Clear Preview",
              onPressed: clearData,
            ),
          _isRefreshing
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  tooltip: "Refresh Printers",
                  onPressed: () => scanDevices(showSuccessMessage: true),
                ),
        ],
      ),
      body: Container(
        color: AppColors.kSecondaryColor,
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(16), child: buildTopCard()),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildCardContent(
                  child: data == null
                      ? Center(
                          child: Text(
                            "No Data to Preview",
                            style: GoogleFonts.robotoMono(
                              color: Colors.grey[600],
                            ),
                          ),
                        )
                      : ReceiptPreview(
                          data: data!,
                          onPrint: printReceipt,
                          isPrinting: _isPrinting,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
