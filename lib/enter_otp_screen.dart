import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/gestures.dart';
import 'dart:ui';
import 'package:pinput/pinput.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_account_screen.dart';
import 'home_screen.dart';
import 'constant/app_assets.dart';

class EnterOtpScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final String countryCode;

  const EnterOtpScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  State<EnterOtpScreen> createState() => _EnterOtpScreenState();
}

class _EnterOtpScreenState extends State<EnterOtpScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;

  void _verifyOTP() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty || pin.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the 6-digit OTP')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: pin,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

        final user = FirebaseAuth.instance.currentUser;
        bool userExists = false;
        if (user != null) {
          final token = await user.getIdToken();
          if (token != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString("auth_token", token);
          }

          // 1. Try searching by Document ID (UID) first - Most efficient
          var docSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          DocumentSnapshot? userDoc;

          if (docSnapshot.exists) {
            userDoc = docSnapshot;
          } else {
            // 2. Search by UID field (for users created with auto-ID but having UID field)
            var querySnapshot = await FirebaseFirestore.instance
                .collection('users')
                .where('uid', isEqualTo: user.uid)
                .limit(1)
                .get();

            if (querySnapshot.docs.isNotEmpty) {
              userDoc = querySnapshot.docs.first;
            } else {
              // 3. Fallback to Phone Number (Legacy Users)
              String searchPhone = widget.phoneNumber;
              // Search for both formats (with and without +91)
              var phoneQuery = await FirebaseFirestore.instance
                  .collection('users')
                  .where('mobileNumber', whereIn: [searchPhone, '+91$searchPhone', searchPhone.startsWith('+91') ? searchPhone.substring(3) : '+91$searchPhone'])
                  .limit(1)
                  .get();

              if (phoneQuery.docs.isNotEmpty) {
                userDoc = phoneQuery.docs.first;
                // Migrate legacy user by adding UID to their document
                await userDoc.reference.update({'uid': user.uid});
              }
            }
          }

          if (userDoc != null) {
            userExists = true;
            if (token != null) {
              await userDoc.reference.update({'token': token});
            }
            final data = userDoc.data() as Map<String, dynamic>;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_name', data['name'] ?? '');
            await prefs.setString('user_email', data['email'] ?? '');
            await prefs.setString('user_mobile', data['mobileNumber'] ?? '');
          }
        }

      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        if (userExists) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => CreateAccountScreen(
                phoneNumber: widget.phoneNumber,
                countryCode: widget.countryCode,
              ),
            ),
            (route) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? 'Invalid OTP')));
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Define the default pin theme
    final defaultPinTheme = PinTheme(
      width: 52,
      height: 60,
      textStyle: const TextStyle(
        fontSize: 24,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
    );

    // Theme when focused
    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.white, width: 1.5),
    );

    // Theme when filled
    final submittedPinTheme = defaultPinTheme.copyDecorationWith(
      color: Colors.white.withOpacity(0.1),
      border: Border.all(color: Colors.white.withOpacity(0.2)),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leadingWidth: 200,
        leading: GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: Row(
            children: const [
              SizedBox(width: 24),
              Icon(Icons.arrow_back, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Back to Login',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.signupBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Section with Logo
                Expanded(
                  child: Center(
                    child: Image.asset(
                      AppAssets.kashishWhiteSignup,
                      width: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const Spacer(flex: 1),
                // Bottom Section with BackdropFilter
                Expanded(
                  flex: 0,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Enter OTP',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 16),
                              RichText(
                                text: TextSpan(
                                  text:
                                      "We've sent a 6-digit OTP to ${widget.phoneNumber}. ",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white.withOpacity(0.8),
                                    fontWeight: FontWeight.w400,
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "Edit Number",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.pop(context);
                                        },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),

                              // OTP Input Field
                              SizedBox(
                                width: double.infinity,
                                child: Pinput(
                                  controller: _pinController,
                                  length: 6,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  defaultPinTheme: defaultPinTheme,
                                  focusedPinTheme: focusedPinTheme,
                                  submittedPinTheme: submittedPinTheme,
                                  showCursor: true,
                                  cursor: Container(
                                    width: 2,
                                    height: 24,
                                    color: Colors.white,
                                  ),
                                  onCompleted: (pin) {
                                    _verifyOTP();
                                  },
                                ),
                              ),

                              const SizedBox(height: 32),

                              // Resend OTP
                              Row(
                                children: [
                                  Text(
                                    "Resend OTP in ",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                  const Text(
                                    "00:30",
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 32),

                              // Verify Button
                              Container(
                                width: double.infinity,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF0419D), // Pink
                                      Color(0xFF4C75F2), // Blue
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFF0419D,
                                      ).withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _verifyOTP,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Text(
                                          'Verify OTP',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
