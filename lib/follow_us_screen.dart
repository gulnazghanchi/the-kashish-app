import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'constant/app_assets.dart';

class FollowUsScreen extends StatelessWidget {
  const FollowUsScreen({super.key});

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Follow Us',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Connect with KASHISH on social media and stay updated with the latest news, events, and announcements!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.globe,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'Website',
                    url: 'http://www.mumbaiqueerfest.com/',
                    iconBgColor: const Color(0xFF6B7280), // Neutral grey
                  ),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.instagram,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'Instagram',
                    url: 'http://instagram.com/KASHISHfilmfest',
                    iconGradient: const LinearGradient(
                      colors: [
                        Color(0xFFf09433),
                        Color(0xFFe6683c),
                        Color(0xFFdc2743),
                        Color(0xFFcc2366),
                        Color(0xFFbc1888),
                      ],
                      begin: Alignment.bottomLeft,
                      end: Alignment.topRight,
                    ),
                  ),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.facebookF,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'Facebook',
                    url: 'http://www.facebook.com/KashishFilmfest',
                    iconBgColor: const Color(
                      0xFF1877F2,
                    ), // Official Facebook Blue
                  ),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.xTwitter,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'X',
                    url: 'https://x.com/KashishFilmFest',
                    iconBgColor: const Color(0xFF000000), // Official X Black
                  ),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.youtube,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'YouTube',
                    url: 'http://www.youtube.com/user/KASHISHfilmfest',
                    iconBgColor: const Color(
                      0xFFFF0000,
                    ), // Official YouTube Red
                  ),
                  _buildSocialItem(
                    icon: const FaIcon(
                      FontAwesomeIcons.linkedinIn,
                      color: Colors.white,
                      size: 26,
                    ),
                    title: 'LinkedIn',
                    url: 'https://www.linkedin.com/company/KashishFilmfest',
                    iconBgColor: const Color(
                      0xFF0A66C2,
                    ), // Official LinkedIn Blue
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialItem({
    required Widget icon,
    required String title,
    required String url,
    Color? iconBgColor,
    Gradient? iconGradient,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: () => _launchUrl(url),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  gradient: iconGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: icon,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Icon(
                Icons.open_in_new,
                color: Colors.white.withOpacity(0.3),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
