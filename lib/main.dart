import 'package:flutter/material.dart';
import 'dart:convert';
import 'printer/printer_page.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Pusri Printer',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        textTheme: GoogleFonts.robotoTextTheme(),
      ),
      initialRoute: '/',
      builder: (context, child) => child!,
      onGenerateRoute: (settings) {
        Map<String, dynamic>? jsonData;
        bool wasLinkOpened = false;
        bool parseFailed = false;

        if (settings.name != null && settings.name != '/') {
          wasLinkOpened = true;
          final uri = Uri.parse(settings.name!);
          final data = uri.queryParameters['data'];

          if (data != null) {
            try {
              final decoded = Uri.decodeComponent(data);
              jsonData = json.decode(decoded);
            } catch (_) {
              try {
                jsonData = json.decode(data);
              } catch (e) {
                debugPrint("❌ Failed to parse deep link JSON: $e");
                jsonData = null;
                parseFailed = true;
              }
            }
          }
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!wasLinkOpened) return;

          final context = navigatorKey.currentContext;
          if (context == null) return;

          if (jsonData != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ Data loaded successfully from the link!'),
                backgroundColor: Colors.green,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  parseFailed
                      ? '❌ Failed to read data. The link might be broken.'
                      : '🤔 Link opened, but no data was found.',
                ),
                backgroundColor: parseFailed ? Colors.red : Colors.orange,
              ),
            );
          }
        });

        return MaterialPageRoute(
          builder: (_) => PrinterPage(dataFromLink: jsonData),
        );
      },
    );
  }
}
