import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InfoLineEdit extends StatelessWidget {
  final String label;
  final String value;

  const InfoLineEdit({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        label.trim().isEmpty ? value : "$label: $value",
        style: GoogleFonts.robotoMono(fontSize: 14),
      ),
    );
  }
}
