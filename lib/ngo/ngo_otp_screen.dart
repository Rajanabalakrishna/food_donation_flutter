// lib/ngo/screens/ngo_otp_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:food_donate/constants/utils.dart';

import 'ngoAuthService.dart';

class NgoOtpVerificationScreen extends StatefulWidget {
  static const String routeName = '/ngo-otp';
  final String email;

  const NgoOtpVerificationScreen({super.key, required this.email});

  @override
  State<NgoOtpVerificationScreen> createState() =>
      _NgoOtpVerificationScreenState();
}

class _NgoOtpVerificationScreenState extends State<NgoOtpVerificationScreen> {
  final List<TextEditingController> _controllers =
  List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  Timer? _timer;
  int _start = 30;
  bool _isResendAvailable = false;
  bool _isVerifying = false;
  final ngoAuthService = NgoAuthService();

  final Color _primaryColor = const Color(0xFF13EC25);

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var c in _controllers) {
      c.dispose();
    }
    for (var n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  void startTimer() {
    setState(() {
      _start = 30;
      _isResendAvailable = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          timer.cancel();
          _isResendAvailable = true;
        });
      } else {
        setState(() => _start--);
      }
    });
  }

  void _onChanged(String value, int index) {
    if (value.isNotEmpty) {
      if (index < 3) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    } else {
      if (index > 0) {
        FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
      }
    }
  }

  Future<void> _verifyOtp() async {
    String otp = _controllers.map((c) => c.text).join();
    if (otp.length != 4) {
      showSnackBar(context, "Please enter the complete 4-digit OTP.");
      return;
    }

    setState(() => _isVerifying = true);

    bool isVerified = await ngoAuthService.verifyNgoOtp(
      email: widget.email,
      otp: otp,
      context: context,
    );

    setState(() => _isVerifying = false);

    if (isVerified) {
      // ✅ OTP verified → Go to NGO Login
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/ngo-login',
            (route) => false,
      );
    } else {
      showSnackBar(context, "OTP verification failed. Please try again.");
      // Go back to signup
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/ngo-signup',
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0D1B0F);
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey[500];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? Colors.grey[800] : Colors.grey[100],
          ),
          child: IconButton(
            icon:
            Icon(Icons.arrow_back_ios_new, size: 20, color: textColor),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        centerTitle: true,
        title: Text(
          "Verify NGO Email",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // NGO icon badge
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.volunteer_activism,
                      size: 48, color: _primaryColor),
                ),
                const SizedBox(height: 24),
                Text(
                  "Enter verification code",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(
                        fontSize: 16, color: subTextColor, height: 1.5),
                    children: [
                      const TextSpan(
                          text: "We've sent a 4-digit code to\n"),
                      TextSpan(
                        text: widget.email,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, color: textColor),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // OTP Input Boxes
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (index) {
                    return Container(
                      width: 64,
                      height: 64,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.grey[800] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                        border: Border.all(
                          color: _focusNodes[index].hasFocus
                              ? _primaryColor
                              : (isDark
                              ? Colors.grey[700]!
                              : Colors.grey[200]!),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: TextField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                          cursorColor: _primaryColor,
                          decoration: const InputDecoration(
                            counterText: "",
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: (value) => _onChanged(value, index),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 40),

                // Timer & Resend
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.schedule, size: 20, color: textColor),
                    const SizedBox(width: 8),
                    Text(
                      "00:${_start.toString().padLeft(2, '0')}",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isResendAvailable ? () => startTimer() : null,
                  child: Text(
                    "Resend code",
                    style: TextStyle(
                      color:
                      _isResendAvailable ? _primaryColor : subTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Verify Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isVerifying ? null : _verifyOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: _primaryColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isVerifying
                        ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                        : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Verify & Proceed",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
