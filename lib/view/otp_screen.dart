import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';
import 'package:pinput/pinput.dart';
import 'dart:async';

class OtpScreen extends StatefulWidget {
  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _start = 10;
  bool _isVerifying = false; //  Separate local state for verify button only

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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(backgroundColor: Colors.black, elevation: 0),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SafeArea(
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
               SizedBox(height: 20),
              Text(
                'Enter the verification code we just sent to your number ${_maskPhone(phone)}',
                style:  TextStyle(fontFamily: "B"),
              ),
               SizedBox(height: 30),
              Pinput(
                length: 6,
                controller: _codeController,
                keyboardType: TextInputType.number,
                defaultPinTheme: PinTheme(
                  width: 50,
                  height: 50,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                focusedPinTheme: PinTheme(
                  width: 50,
                  height: 50,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.black, width: 2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
               SizedBox(height: 30),

              // Timer + Resend section

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _start > 0 ? '$_start s' : 'Didn\'t get OTP? ',
                    style: TextStyle(
                      color: _start > 0 ? Colors.red : Colors.black, //  Red when timer active
                    ),
                  ),

                  if (_start == 0)
                    RichText(
                      text: TextSpan(
                        text: 'Resend',
                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            startTimer();
                            await authProvider.sendCode(phone: phone, context: context);
                          },
                      ),
                    ),
                ],
              ),

               SizedBox(height: 30),

              // ✅ Verify OTP Button (independent loading)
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
                ),
                child: _isVerifying
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Verify OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
