import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';
import 'package:pinput/pinput.dart';
import 'dart:async';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _start = 10;
  bool _isVerifying = false;

  void startTimer() {
    _start = 10;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        timer.cancel();
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  // ✅ Mask phone number except last two digits
  String _maskPhone(String phone) {
    if (phone.startsWith('+91')) {
      String number = phone.substring(3);
      if (number.length > 2) {
        String masked = '*' * (number.length - 2) + number.substring(number.length - 2);
        return '+91 $masked';
      }
      return phone;
    } else {
      if (phone.length > 2) {
        String masked = '*' * (phone.length - 2) + phone.substring(phone.length - 2);
        return '+91 $masked';
      }
      return '+91 $phone';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final phone = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(backgroundColor: Colors.black, elevation: 0),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 130, child: Image.asset("assets/images/login_ui_2.png")),
                const SizedBox(height: 30),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      "OTP Verification",
                      style: TextStyle(fontFamily: "A", fontSize: 15),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Enter the verification code we just sent to your number ${_maskPhone(phone)}',
                  style: const TextStyle(fontFamily: "B"),
                ),
                const SizedBox(height: 30),

                // ✅ Curved OTP Boxes with Red Digits
                Pinput(
                  length: 6,
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  defaultPinTheme: PinTheme(
                    width: 55,
                    height: 55,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      color: Colors.red, // ✅ OTP digits appear red
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black54),
                      borderRadius: BorderRadius.circular(15), // ✅ Curved edges
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                  focusedPinTheme: PinTheme(
                    width: 55,
                    height: 55,
                    textStyle: const TextStyle(
                      fontSize: 22,
                      color: Colors.red, // ✅ Red even when focused
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.black, width: 2),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Timer + Resend section
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _start > 0 ? '$_start s' : 'Didn\'t get OTP? ',
                      style: TextStyle(
                        color: _start > 0 ? Colors.red : Colors.black,
                      ),
                    ),
                    if (_start == 0)
                      RichText(
                        text: TextSpan(
                          text: 'Resend',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () async {
                              startTimer();
                              await authProvider.sendCode(phone: phone, context: context);
                            },
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 30),

                // ✅ Verify OTP Button
                ElevatedButton(
                  onPressed: _isVerifying
                      ? null
                      : () async {
                    setState(() => _isVerifying = true);
                    final success =
                    await authProvider.verifyCode(_codeController.text.trim());
                    setState(() => _isVerifying = false);

                    if (success) {
                      Navigator.pushReplacementNamed(context, '/home');
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Invalid OTP')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isVerifying
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Verify OTP'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
