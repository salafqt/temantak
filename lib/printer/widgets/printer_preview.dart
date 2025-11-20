import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:pprint/constans.dart';

class ReceiptPreview extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onPrint;
  final bool isPrinting;
  const ReceiptPreview({
    super.key,
    required this.data,
    required this.onPrint,
    this.isPrinting = false,
  });

  // --- Data Access Helpers ---
  String _getString(String key, {String defaultValue = ''}) =>
      (data[key]?.toString() ?? defaultValue).trim();
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPrintButton(),
        const SizedBox(height: 16),
        const Divider(),
        _buildHeader(),
        const Divider(),
        _buildBookingBody(),
        const Divider(),
        _buildBookingFoot(),
        const Divider(),
      ],
    );
  }

  Widget _buildHeader() {
    final companyName = _getString('companyName', defaultValue: 'Teman Pusri');
    // second header line is fixed per request
    const headerSubtitle = "TIKET BOOKING";

    return Center(
      child: Column(
        children: [
          Text(
            companyName,
            style: GoogleFonts.robotoMono(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            headerSubtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.robotoMono(fontSize: 12, letterSpacing: 1.0),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingBody() {
    // Booking-specific fields

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Add "Waktu Masuk" before other booking details
        _buildInfoRow("Kode Booking", _getString('code'), isBold: true),
        _buildInfoRow("Lokasi Muat", _getString('warehouse')),
        _buildInfoRow("Jenis Pemuatan", _getString('type')),
        _buildInfoRow("Jenis Produk", _getString('product')),
        _buildInfoRow("Tonase", _getString('tonase')),
        _buildInfoRow("Prioritas", _getString('priority')),

        const Divider(),

        _buildInfoRow(
          "Ekspeditor / Vendor",
          _getString('expeditor_distributor'),
        ),
        _buildInfoRow("No Polisi", _getString('vehicle_no_reg')),
        _buildInfoRow("Nama Sopir", _getString('driver_name')),
        _buildInfoRow("Tipe Identitas", _getString('identity_type')),
        _buildInfoRow("No Identitas", _getString('identity_number')),
      ],
    );
  }

  Widget _buildBookingFoot() {
    // The QR code data is based on the booking code.
    final qrData = _getString('code');
    final tanggalMasuk = _getString('date');
    final jamMasuk = _getString('time');
    final waktuMasuk = "Waktu Masuk : $tanggalMasuk | $jamMasuk";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Center(
          child: Column(
            children: [
              // Display QR code if data exists, otherwise show a placeholder.
              if (qrData.isNotEmpty)
                QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 120.0,
                  gapless: false, // Recommended for thermal printers
                )
              else
                Container(
                  width: 120,
                  height: 120,
                  color: Colors.grey[200],
                  child: const Center(child: Text("No Code")),
                ),
              const SizedBox(height: 8),
              Text(
                waktuMasuk,
                textAlign: TextAlign.center,
                style: GoogleFonts.robotoMono(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPrintButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isPrinting ? null : onPrint,
        icon: isPrinting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.print),
        label: Text(isPrinting ? "Printing..." : "Print Booking Ticket"),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.kPrimaryColor,

          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    final style = GoogleFonts.robotoMono(
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$label:", style: style),
          Text(value.isEmpty ? "-" : value, style: style),
        ],
      ),
    );
  }
}
