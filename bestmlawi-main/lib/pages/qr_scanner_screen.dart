import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/cart_line_item_model.dart';
import 'package:bestmlawi/models/menu_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    detectionTimeoutMs: 3000,
    torchEnabled: false,
  );
  bool _isHandled = false;
  FirebaseFirestore? db;
  
  @override
  void initState() {
    super.initState();
    controller.start();
    db = FirebaseFirestore.instance;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: brandColor,
          title: Text(
          'Scan QR Code',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        )),
      body: MobileScanner(
        controller: controller,
        onDetect: (result) async {
          if (_isHandled) return;

          final String? code = result.barcodes.first.rawValue;
          print("Detected code: $code");

          if (code != null) {
            _isHandled = true;
            await controller.stop();

            if (mounted) {
              Navigator.pop(context, code);
            }
          }
        },
      ),
    );
  }


}