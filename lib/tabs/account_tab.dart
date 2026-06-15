import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constant/app_assets.dart';
import '../upload_movie_screen.dart';
import '../edit_profile_screen.dart';
import '../my_voted_screen.dart';
import '../contact_kashish_screen.dart';
import '../enter_mobile_screen.dart';
import '../qr_scanner_screen.dart';
import '../follow_us_screen.dart';
import '../schedule_screen.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Image.asset(
                        AppAssets.imageKashishLogo2,
                        height: 50,
                        fit: BoxFit.contain,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QrScannerScreen(),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.qr_code_scanner,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                      // Notifications icon removed as per recent edits
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Profile Card
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('uid', isEqualTo: uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Container(
                          height: 120,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            color: Colors.black.withOpacity(0.5),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                const Color(0xFFAD46FF).withOpacity(0.4),
                                const Color(0xFFF6339A).withOpacity(0.4),
                                const Color(0xFF2B7FFF).withOpacity(0.4),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                            ),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        );
                      }

                      String finalName = '';
                      String contactInfo = 'Update your profile details';
                      String? photoUrl;

                      if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                        final userData =
                            snapshot.data!.docs.first.data()
                                as Map<String, dynamic>;
                        final dbName = userData['name']?.toString() ?? '';
                        finalName = dbName.isNotEmpty ? dbName : finalName;
                        contactInfo =
                            userData['email'] ??
                            userData['mobileNumber'] ??
                            contactInfo;
                        photoUrl = userData['photoUrl'] ?? user?.photoURL;
                      } else if (user != null) {
                        final dbName = user.displayName ?? '';
                        finalName = dbName.isNotEmpty ? dbName : finalName;
                        contactInfo =
                            user.email ?? user.phoneNumber ?? contactInfo;
                        photoUrl = user.photoURL;
                      }

                      return Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: Colors.black.withOpacity(0.5),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFFAD46FF).withOpacity(0.4),
                              const Color(0xFFF6339A).withOpacity(0.4),
                              const Color(0xFF2B7FFF).withOpacity(0.4),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFF0419D),
                                        Color(0xFF4C75F2),
                                      ],
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 36,
                                    backgroundColor: const Color(
                                      0xFF1E1428,
                                    ), // Inner dark
                                    backgroundImage: photoUrl != null
                                        ? NetworkImage(photoUrl)
                                        : null,
                                    child: photoUrl == null
                                        ? const Icon(
                                            Icons.person_outline,
                                            size: 40,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF8A2E6D),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    finalName,
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    contactInfo,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Menu Items
                  _buildMenuItem(
                    icon: Image.asset(
                      AppAssets.accountEditProfile,
                      width: 40,
                      height: 40,
                    ),
                    title: 'Edit Profile',
                    subtitle: 'Update your personal information',
                    onTap: () async {
                      final snapshot = await FirebaseFirestore.instance
                          .collection('users')
                          .where('uid', isEqualTo: uid)
                          .limit(1)
                          .get();

                      if (snapshot.docs.isNotEmpty && context.mounted) {
                        final doc = snapshot.docs.first;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(
                              documentId: doc.id,
                              userData: doc.data(),
                            ),
                          ),
                        );
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Could not find user profile data.'),
                          ),
                        );
                      }
                    },
                  ),
                  // _buildMenuItem(
                  //   icon: Icons.movie_creation_outlined,
                  //   iconColor: const Color(0xFF4CAF50),
                  //   iconBackgroundColor: const Color(0xFF4CAF50).withOpacity(0.2),
                  //   title: 'Upload Movies',
                  //   subtitle: 'Add new movies to the database',
                  //   onTap: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (_) => const UploadMovieScreen()),
                  //     );
                  //   },
                  // ),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .where('uid', isEqualTo: uid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      String badgeCount = '0';
                      if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                        final userData =
                            snapshot.data!.docs.first.data()
                                as Map<String, dynamic>;
                        final votedMovies = List<String>.from(
                          userData['votedMovies'] ?? [],
                        );
                        badgeCount = votedMovies.length.toString();
                      }

                      return _buildMenuItem(
                        icon: Image.asset(
                          AppAssets.accountMyVoted,
                          width: 40,
                          height: 40,
                        ),
                        title: 'My Voted Movies',
                        subtitle: 'View all your votes and favorites',
                        badge: badgeCount == '0' ? null : badgeCount,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyVotedScreen(),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    title: 'Schedule',
                    subtitle: 'View the festival schedule',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ScheduleScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.group_add_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    title: 'Follow Us',
                    subtitle: 'Connect with us on social media',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const FollowUsScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Image.asset(
                      AppAssets.accountContact,
                      width: 40,
                      height: 40,
                    ),

                    title: 'Contact KASHISH',
                    subtitle: 'Get help and support',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ContactKashishScreen(),
                        ),
                      );
                    },
                  ),
                  _buildMenuItem(
                    icon: Image.asset(
                      AppAssets.accountLogout,
                      width: 40,
                      height: 40,
                    ),
                    title: 'Logout',
                    subtitle: 'Sign out of your account',
                    onTap: () => _showLogoutDialog(context),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _showDeleteAccountDialog(context),
                    child: const Text(
                      'Delete Account',
                      style: TextStyle(
                        color: Color(0xFFCF1176),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 48),
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        );
                      }
                      if (snapshot.hasError) {
                        // Fallback to pubspec version if native plugin fails (e.g. requires app restart)
                        return Text(
                          'Version 1.0.4 (5)',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        );
                      }
                      if (snapshot.hasData) {
                        return Text(
                          'Version ${snapshot.data!.version} (${snapshot.data!.buildNumber})',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 12,
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                  const SizedBox(height: 120), // Spacing for bottom nav bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    bool isDeleting = false;

    showDialog(
      context: context,
      barrierDismissible:
          false, // Prevent dismissing by tapping outside when deleting
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(horizontal: 40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFFAD46FF).withOpacity(0.2), // Deep Purple
                        const Color(0xFFF6339A).withOpacity(0.2), // Pink
                        const Color(0xFF2B7FFF).withOpacity(0.2), // Indigo
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Delete Icon
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.redAccent.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_forever_outlined,
                          color: Colors.redAccent,
                          size: 54,
                        ),
                      ),
                      const SizedBox(height: 15),
                      // Title
                      const Text(
                        'Delete Account',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Subtitle
                      Text(
                        'Are you sure, you want to delete this account? Your all the data will be deleted.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.08),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: isDeleting
                                  ? null
                                  : () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: isDeleting
                                    ? null
                                    : const LinearGradient(
                                        colors: [
                                          Color(0xFFFF5252),
                                          Color(0xFFFF1744),
                                        ],
                                      ),
                                color: isDeleting
                                    ? Colors.grey.withOpacity(0.2)
                                    : null,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: isDeleting
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: const Color(
                                            0xFFFF5252,
                                          ).withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: isDeleting
                                    ? null
                                    : () async {
                                        setState(() {
                                          isDeleting = true;
                                        });

                                        try {
                                          final user =
                                              FirebaseAuth.instance.currentUser;
                                          final uid = user?.uid ?? '';

                                          if (uid.isNotEmpty) {
                                            // 1. Fetch user document to get votedMovies and document ID
                                            final snapshot =
                                                await FirebaseFirestore.instance
                                                    .collection('users')
                                                    .where(
                                                      'uid',
                                                      isEqualTo: uid,
                                                    )
                                                    .limit(1)
                                                    .get();

                                            if (snapshot.docs.isNotEmpty) {
                                              final userDoc =
                                                  snapshot.docs.first;
                                              final userData = userDoc.data();
                                              final votedMovies =
                                                  List<String>.from(
                                                    userData['votedMovies'] ??
                                                        [],
                                                  );

                                              // 2. Decrement votes in movies collection for each voted movie
                                              for (final movieId
                                                  in votedMovies) {
                                                try {
                                                  await FirebaseFirestore
                                                      .instance
                                                      .collection('movies')
                                                      .doc(movieId)
                                                      .update({
                                                        'votes':
                                                            FieldValue.increment(
                                                              -1,
                                                            ),
                                                      });
                                                } catch (e) {
                                                  debugPrint(
                                                    'Failed to decrement votes for movie $movieId: $e',
                                                  );
                                                }
                                              }

                                              // 3. Delete the user document in Firestore
                                              await FirebaseFirestore.instance
                                                  .collection('users')
                                                  .doc(userDoc.id)
                                                  .delete();
                                            }
                                          }

                                          // 4. Delete the Auth user
                                          if (user != null) {
                                            await user.delete();
                                          }

                                          // 5. Clear SharedPreferences
                                          final prefs =
                                              await SharedPreferences.getInstance();
                                          await prefs.clear();

                                          if (context.mounted) {
                                            // Close the dialog first
                                            Navigator.pop(context);
                                            // Redirect to EnterMobileScreen
                                            Navigator.of(
                                              context,
                                            ).pushAndRemoveUntil(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const EnterMobileScreen(),
                                              ),
                                              (route) => false,
                                            );
                                          }
                                        } on FirebaseAuthException catch (e) {
                                          if (context.mounted) {
                                            setState(() {
                                              isDeleting = false;
                                            });
                                            if (e.code ==
                                                'requires-recent-login') {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'For security reasons, please log out and sign in again before deleting your account.',
                                                  ),
                                                  backgroundColor:
                                                      Colors.redAccent,
                                                ),
                                              );
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    'Failed to delete account: ${e.message}',
                                                  ),
                                                  backgroundColor:
                                                      Colors.redAccent,
                                                ),
                                              );
                                            }
                                          }
                                        } catch (e) {
                                          if (context.mounted) {
                                            setState(() {
                                              isDeleting = false;
                                            });
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text('Error: $e'),
                                                backgroundColor:
                                                    Colors.redAccent,
                                              ),
                                            );
                                          }
                                        }
                                      },
                                child: isDeleting
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Submit',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFAD46FF).withOpacity(0.2), // Deep Purple
                    const Color(0xFFF6339A).withOpacity(0.2), // Pink
                    const Color(0xFF2B7FFF).withOpacity(0.2), // Indigo
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logout Icon
                  SvgPicture.asset(AppAssets.logout, width: 110, height: 110),
                  const SizedBox(height: 15),
                  // Title
                  const Text(
                    'Logout Confirmation',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Subtitle
                  Text(
                    'Are you sure you want to logout? You\'ll need to sign in again to access your account.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.08),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF5252), Color(0xFFFF1744)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF5252).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              await FirebaseAuth.instance.signOut();
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.clear();
                              if (context.mounted) {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (_) => const EnterMobileScreen(),
                                  ),
                                  (route) => false,
                                );
                              }
                            },
                            child: const Text(
                              'Logout',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required Widget icon,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D263B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),
        leading: icon,
        horizontalTitleGap: 20,
        minLeadingWidth: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF8A2E6D),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.white.withOpacity(0.5),
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
