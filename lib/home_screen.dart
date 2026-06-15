import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:the_kashish_app/constant/app_assets.dart';
import 'tabs/home_tab.dart';
import 'tabs/movies_tab.dart';
import 'tabs/nominated_movies_tab.dart';
import 'tabs/account_tab.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'enter_mobile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static void changeTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_HomeScreenState>();
    state?.changeTab(index);
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  final List<Widget> _tabs = [
    const HomeTab(),
    const MoviesTab(),
    const NominatedMoviesTab(),
    const AccountTab(),
  ];

  @override
  void initState() {
    super.initState();
    _listenToSession();
  }

  void _listenToSession() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final localToken = prefs.getString('auth_token');

    FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snapshot) async {
          if (snapshot.exists) {
            final userData = snapshot.data() as Map<String, dynamic>;
            final serverToken = userData['token'];

            if (serverToken != null &&
                localToken != null &&
                serverToken != localToken) {
              // Token changed, indicating login on another device
              await FirebaseAuth.instance.signOut();
              await prefs.clear();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const EnterMobileScreen()),
                  (route) => false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Logged in from another device. Please sign in again.',
                    ),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            }
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFF1E1428), // Dark purple background
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: IndexedStack(index: _currentIndex, children: _tabs),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF2D263B), // Dark nav bar
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              selectedItemColor: const Color(0xFFF0419D), // Pink color
              unselectedItemColor: Colors.white.withOpacity(0.6),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppAssets.icHome,
                    colorFilter: ColorFilter.mode(
                      Colors.white.withOpacity(0.6),
                      BlendMode.srcIn,
                    ),
                  ),
                  activeIcon: SvgPicture.asset(
                    AppAssets.icHome,
                    colorFilter: ColorFilter.mode(
                      const Color(0xFFF0419D),
                      BlendMode.srcIn,
                    ),
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppAssets.icMovies,
                    colorFilter: ColorFilter.mode(
                      Colors.white.withOpacity(0.6),
                      BlendMode.srcIn,
                    ),
                  ),
                  activeIcon: SvgPicture.asset(
                    AppAssets.icMovies,
                    colorFilter: ColorFilter.mode(
                      const Color(0xFFF0419D),
                      BlendMode.srcIn,
                    ),
                  ),
                  label: 'Movies',
                ),
                BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppAssets.icNominatedMovie,
                    colorFilter: ColorFilter.mode(
                      Colors.white.withOpacity(0.6),
                      BlendMode.srcIn,
                    ),
                  ),
                  activeIcon: SvgPicture.asset(
                    AppAssets.icNominatedMovie,
                    colorFilter: ColorFilter.mode(
                      const Color(0xFFF0419D),
                      BlendMode.srcIn,
                    ),
                  ),
                  label: 'Audience Award',
                ),
                BottomNavigationBarItem(
                  icon: SvgPicture.asset(
                    AppAssets.icAccount,
                    colorFilter: ColorFilter.mode(
                      Colors.white.withOpacity(0.6),
                      BlendMode.srcIn,
                    ),
                  ),
                  activeIcon: Icon(Icons.person),
                  label: 'Account',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
