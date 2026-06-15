import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';
import 'constant/app_assets.dart';

class CreateAccountScreen extends StatefulWidget {
  final String phoneNumber;
  final String countryCode;

  const CreateAccountScreen({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
  });

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _mobileController.text = widget.phoneNumber;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 20.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    Widget? prefixIcon,
    bool readOnly = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        cursorColor: Colors.white,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 20,
          ),
          prefixIcon: prefixIcon,
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        iconTheme: const IconThemeData(color: Colors.white),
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
                      AppAssets.imageKashishLogo2,
                      height: 50,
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
                          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Please enter your details to continue",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white.withOpacity(0.7),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Full Name
                                _buildLabel('Full Name'),
                                _buildTextField(
                                  controller: _nameController,
                                  hintText: 'Enter full name',
                                  keyboardType: TextInputType.name,
                                ),

                                // Email Address
                                _buildLabel('Email Address'),
                                _buildTextField(
                                  controller: _emailController,
                                  hintText: 'Enter email address',
                                  keyboardType: TextInputType.emailAddress,
                                ),

                                // Mobile Number
                                _buildLabel('Mobile Number'),
                                _buildTextField(
                                  controller: _mobileController,
                                  hintText: 'Enter mobile number',
                                  keyboardType: TextInputType.phone,
                                  readOnly: true,
                                  prefixIcon: const Padding(
                                    padding: EdgeInsets.only(
                                      left: 20.0,
                                      right: 12.0,
                                    ),
                                    child: Icon(
                                      Icons.phone_android_outlined,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 40),

                                // Register Button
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
                                    onPressed: _isLoading
                                        ? null
                                        : () async {
                                            final name = _nameController.text
                                                .trim();
                                            final email = _emailController.text
                                                .trim();
                                            final mobile = _mobileController
                                                .text
                                                .trim();

                                            if (name.isEmpty ||
                                                email.isEmpty ||
                                                mobile.isEmpty) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Please fill all details',
                                                  ),
                                                ),
                                              );
                                              return;
                                            }

                                            setState(() => _isLoading = true);

                                            try {
                                              final prefs =
                                                  await SharedPreferences.getInstance();
                                              final token =
                                                  prefs.getString(
                                                    'auth_token',
                                                  ) ??
                                                  '';

                                              final user = FirebaseAuth
                                                  .instance
                                                  .currentUser;
                                              final uid = user?.uid ?? '';

                                              await FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(uid)
                                                  .set({
                                                    'uid': uid,
                                                    'name': name,
                                                    'email': email,
                                                    'mobileNumber': mobile,
                                                    'countryCode':
                                                        widget.countryCode,
                                                    'token': token,
                                                    'createdAt':
                                                        FieldValue.serverTimestamp(),
                                                  }, SetOptions(merge: true));

                                              await prefs.setString(
                                                'user_name',
                                                name,
                                              );
                                              await prefs.setString(
                                                'user_email',
                                                email,
                                              );
                                              await prefs.setString(
                                                'user_mobile',
                                                mobile,
                                              );

                                              if (mounted) {
                                                Navigator.pushAndRemoveUntil(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const HomeScreen(),
                                                  ),
                                                  (route) => false,
                                                );
                                              }
                                            } catch (e) {
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text('Error: $e'),
                                                  ),
                                                );
                                              }
                                            } finally {
                                              if (mounted)
                                                setState(
                                                  () => _isLoading = false,
                                                );
                                            }
                                          },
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
                                            'Register',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.0,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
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
