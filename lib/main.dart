import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(App(preferences: preferences));
}

class App extends StatelessWidget {
  const App({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomePage(preferences: preferences),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.preferences});

  final SharedPreferences preferences;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _storageKey = 'qrText';
  static const _demoText = 'https://google.com';

  late String qrText;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    qrText = widget.preferences.getString(_storageKey) ?? '';
    _controller = TextEditingController(text: qrText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String value) async {
    setState(() => qrText = value);
    try {
      await widget.preferences.setString(_storageKey, value);
    } on Exception {
      debugPrint('Unable to save QR text.');
    }
  }

  Widget _buildQr(BuildContext context, BoxConstraints constraints) {
    final data = qrText.isEmpty ? _demoText : qrText;
    // QR version 40-L holds at most 2,953 bytes in byte mode.
    const maxBytes = 2953;
    if (data.length > maxBytes || utf8.encode(data).length > maxBytes) {
      return const Center(
        child: Text(
          'Text is too long for a QR code.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final code = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.L,
    );
    final size = constraints.biggest.shortestSide;
    // A QR symbol needs a white margin of four modules on every side.
    final quietZone = size * 4 / (code.moduleCount + 8);
    return QrImageView.withQr(
      qr: code,
      size: size,
      padding: EdgeInsets.all(quietZone),
      backgroundColor: Colors.white,
      semanticsLabel: 'QR code',
    );
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(16));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  labelText: 'QR Text',
                  hintText: 'Enter text / URL',
                  border: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Colors.black, width: 2),
                  ),
                  floatingLabelStyle: const TextStyle(color: Colors.black),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: LayoutBuilder(builder: _buildQr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
