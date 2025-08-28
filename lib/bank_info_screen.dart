import 'package:flutter/material.dart';
import 'package:vietqr_gen/vietqr_generator.dart';
import 'payment_qr_screen.dart';

class BankInfoScreen extends StatefulWidget {
  const BankInfoScreen({super.key});

  @override
  State<BankInfoScreen> createState() => _BankInfoScreenState();
}

class _BankInfoScreenState extends State<BankInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  Bank? selectedBank;
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  // Format number with thousand separators
  String formatNumber(String text) {
    if (text.isEmpty) return '';
    text = text.replaceAll(RegExp(r'[^\d]'), '');
    if (text.isEmpty) return '';
    final number = int.parse(text);
    final format = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return text.replaceAllMapped(format, (Match m) => '${m[1]},');
  }

  void _onAmountChanged(String value) {
    String newValue = value.replaceAll(RegExp(r'[^\d]'), '');
    if (newValue.isEmpty) {
      _amountController.text = '';
    } else {
      final formattedValue = formatNumber(newValue);
      _amountController.value = TextEditingValue(
        text: formattedValue,
        selection: TextSelection.collapsed(offset: formattedValue.length),
      );
    }
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _amountController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Thông tin chuyển khoản',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Thông tin người nhận',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E88E5),
                ),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<Bank>(
                value: selectedBank,
                decoration: const InputDecoration(
                  labelText: 'Ngân hàng',
                  prefixIcon:
                      Icon(Icons.account_balance, color: Color(0xFF1E88E5)),
                  border: OutlineInputBorder(),
                ),
                items: Bank.values.map((Bank bank) {
                  return DropdownMenuItem<Bank>(
                    value: bank,
                    child: Text(bank.toString().split('.').last),
                  );
                }).toList(),
                onChanged: (Bank? value) {
                  setState(() {
                    selectedBank = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Vui lòng chọn ngân hàng';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _accountNumberController,
                decoration: const InputDecoration(
                  labelText: 'Số tài khoản',
                  prefixIcon: Icon(Icons.credit_card, color: Color(0xFF1E88E5)),
                  hintText: 'Nhập số tài khoản',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tài khoản';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Thông tin giao dịch',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E88E5),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Số tiền',
                  prefixIcon:
                      const Icon(Icons.attach_money, color: Color(0xFF1E88E5)),
                  suffixText: 'VNĐ',
                  suffixStyle: TextStyle(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                  hintText: 'Nhập số tiền cần chuyển',
                ),
                keyboardType: TextInputType.number,
                onChanged: _onAmountChanged,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số tiền';
                  }
                  try {
                    final amount = value.replaceAll(RegExp(r'[^\d]'), '');
                    double.parse(amount);
                  } catch (e) {
                    return 'Số tiền không hợp lệ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(
                  labelText: 'Nội dung chuyển khoản',
                  prefixIcon: Icon(Icons.message, color: Color(0xFF1E88E5)),
                  hintText: 'Nhập nội dung chuyển khoản',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 32),
              Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1E88E5).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final amount = _amountController.text
                          .replaceAll(RegExp(r'[^\d]'), '');
                      final bankInfo = BankInfo(
                        bank: selectedBank!,
                        accountNumber: _accountNumberController.text,
                        amount: double.parse(amount),
                        message: _messageController.text,
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              PaymentQRScreen(bankInfo: bankInfo),
                        ),
                      );
                    }
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Text(
                      'Tạo mã QR',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
