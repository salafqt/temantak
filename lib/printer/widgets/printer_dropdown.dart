import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class PrinterDropdown extends StatelessWidget {
  final List<BluetoothInfo> devices;
  final BluetoothInfo? selectedDevice;
  final String selectedPaperSize;
  final ValueChanged<BluetoothInfo?> onDeviceChanged;
  final ValueChanged<String> onPaperSizeChanged;

  const PrinterDropdown({
    super.key,
    required this.devices,
    required this.selectedDevice,
    required this.selectedPaperSize,
    required this.onDeviceChanged,
    required this.onPaperSizeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButtonFormField<BluetoothInfo>(
          decoration: InputDecoration(
            labelText: "Select Printer",
            prefixIcon: const Icon(Icons.print, color: Colors.blue),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          value: devices.contains(selectedDevice) ? selectedDevice : null,
          isExpanded: true,
          items: devices.map((d) {
            return DropdownMenuItem(
              value: d,
              child: Text("${d.name} (${d.macAdress})"),
            );
          }).toList(),
          onChanged: onDeviceChanged,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          decoration: InputDecoration(
            labelText: "Paper Size",
            prefixIcon: const Icon(Icons.sticky_note_2, color: Colors.green),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
          ),
          value: selectedPaperSize,
          isExpanded: true,
          items: ["58mm", "80mm"].map((size) {
            return DropdownMenuItem(value: size, child: Text(size));
          }).toList(),
          onChanged: (s) => onPaperSizeChanged(s!),
        ),
      ],
    );
  }
}
