import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:totalx_task/controller/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  bool _isInvalid = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 120,
              child: Image.asset("assets/images/login_ui_1.png"),
            ),
            const SizedBox(height: 50),
            const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Enter Phone Number",
                  style: TextStyle(
                    fontFamily: "A",
                    color: Colors.black,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "Enter Phone Number",
                hintStyle: const TextStyle(fontFamily: "B"),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: _isInvalid ? Colors.red : Colors.black54,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: _isInvalid ? Colors.red : Colors.black,
                    width: 2,
                  ),
                ),
              ),
              onChanged: (value) {
                if (_isInvalid && value.length == 10) {
                  setState(() {
                    _isInvalid = false;
                  });
                }
              },
            ),
            if (_isInvalid)
              const Padding(
                padding: EdgeInsets.only(top: 8.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Please enter a valid 10-digit number",
                    style: TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            RichText(
              textAlign: TextAlign.start,
              text: TextSpan(
                text: "By Continuing, I agree to TotalX’s ",
                style: const TextStyle(color: Colors.black, fontSize: 14),
                children: [
                  TextSpan(
                    text: "Terms and Conditions",
                    style: const TextStyle(color: Colors.blue),
                    recognizer: TapGestureRecognizer()..onTap = () {},
                  ),
                  const TextSpan(
                    text: " & ",
                    style: TextStyle(color: Colors.black),
                  ),
                  TextSpan(
                    text: "Privacy Policy",
                    style: const TextStyle(color: Colors.blue),
                    recognizer: TapGestureRecognizer()..onTap = () {},
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isInvalid ? Colors.red : Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: authProvider.isLoading
                    ? null
                    : () async {
                  final phone = _phoneController.text.trim();
                  if (phone.length == 10) {
                    setState(() {
                      _isInvalid = false;
                    });

                    await authProvider.sendCode(
                      phone: '+91$phone',
                      context: context,
                    );
                  } else {
                    setState(() {
                      _isInvalid = true;
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Please enter a valid 10-digit phone number'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: authProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Get OTP',
                  style: TextStyle(color: Colors.white, fontFamily: "A"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
