import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'enter_mobile_screen.dart';
import 'home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'constant/app_assets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to Enter Mobile Screen after 3 seconds
    Future.delayed(const Duration(seconds: 3), () async {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final prefs = await SharedPreferences.getInstance();
          final userName = prefs.getString('user_name');
          final userEmail = prefs.getString('user_email');
          final localToken = prefs.getString('auth_token');

          if (!mounted) return;

          if (userName != null && userName.isNotEmpty && 
              userEmail != null && userEmail.isNotEmpty && localToken != null) {
            
            // Verify session token against Firestore
            try {
              final userDoc = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .get();
              
              if (userDoc.exists) {
                final serverToken = (userDoc.data() as Map<String, dynamic>)['token'];
                if (serverToken != null && serverToken == localToken) {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                  return;
                }
              }
            } catch (e) {
              debugPrint('Session verification failed: $e');
              // Fallback to Home if Firestore fails but user is authenticated
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
              );
              return;
            }
          }
          
          // If session is invalid or details are missing
          await FirebaseAuth.instance.signOut();
          await prefs.clear();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const EnterMobileScreen()),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const EnterMobileScreen()),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.splashBackground, fit: BoxFit.cover),
          ),

          // Center Logo and Branding
          Center(
            child: Image.asset(
              AppAssets.splashIcon,
              width: 250,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
