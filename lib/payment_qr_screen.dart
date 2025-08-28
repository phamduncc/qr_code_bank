import 'dart:ui' as ui;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:vietqr_gen/vietqr_generator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';

class BankInfo {
  Bank bank;
  String accountNumber;
  double amount;
  String message;

  BankInfo({
    required this.accountNumber,
    required this.amount,
    required this.bank,
    required this.message,
  });
}

class PaymentQRScreen extends StatefulWidget {
  const PaymentQRScreen({super.key, required this.bankInfo});
  final BankInfo bankInfo;

  @override
  State<PaymentQRScreen> createState() => _PaymentQRScreenState();
}

class _PaymentQRScreenState extends State<PaymentQRScreen> {
  final GlobalKey _qrKey = GlobalKey();

  Future<void> _shareQRCode() async {
    try {
      final boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final directory = await getTemporaryDirectory();
      final imagePath = '${directory.path}/qr_code.png';
      final imageFile = File(imagePath);
      await imageFile.writeAsBytes(byteData.buffer.asUint8List());

      final text = 'Mã QR chuyển khoản: ${widget.bankInfo.amount.toStringAsFixed(0)}đ\n'
          'Ngân hàng: ${widget.bankInfo.bank.toString().split('.').last}\n'
          'Số tài khoản: ${widget.bankInfo.accountNumber}\n'
          'Nội dung: ${widget.bankInfo.message}';

      await Share.shareXFiles(
        [XFile(imagePath)],
        text: text,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không thể chia sẻ mã QR. Vui lòng thử lại.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Generate VietQR payload
    final qrPayload = VietQR.generate(
      bank: widget.bankInfo.bank,
      accountNumber: widget.bankInfo.accountNumber,
      amount: widget.bankInfo.amount,
      message: widget.bankInfo.message,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mã QR Chuyển khoản'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareQRCode,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      RepaintBoundary(
                        key: _qrKey,
                        child: Container(
                          color: Colors.white,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              QrImageView(
                                data: qrPayload,
                                version: QrVersions.auto,
                                size: 250.0,
                                backgroundColor: Colors.white,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '${widget.bankInfo.amount.toStringAsFixed(0)}đ',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E88E5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(
                        'Ngân hàng',
                        widget.bankInfo.bank.toString().split('.').last,
                      ),
                      const Divider(),
                      _buildInfoRow(
                        'Số tài khoản',
                        widget.bankInfo.accountNumber,
                      ),
                      const Divider(),
                      _buildInfoRow(
                        'Nội dung CK',
                        widget.bankInfo.message,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
