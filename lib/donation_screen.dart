import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:url_launcher/url_launcher.dart';
import 'constant/app_assets.dart';
import 'dart:io';

class DonationScreen extends StatelessWidget {
  const DonationScreen({super.key});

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
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(AppAssets.otherBackground, fit: BoxFit.cover),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  // Logo at top
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Image.asset(
                      AppAssets.imageKashishLogo2,
                      height: 50,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Header with Back Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Support KASHISH',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Help us keep the festival alive',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Image Card
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 20.0, bottom: 0.0),
                            child: Text(
                              'KASHISH 2026 – We Need Your Support',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                AppAssets.imageDonateMain,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      height: 180,
                                      color: Colors.grey[200],
                                      child: const Icon(
                                        Icons.image,
                                        size: 50,
                                        color: Colors.grey,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // We Need Your Support Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFAD46FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFAD46FF).withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'We need your support',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'KASHISH 2026',
                                      style: TextStyle(
                                        color: Color(0xFFFB64B6),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          ' is a call to everyone to help your favourite festival that is in dire need for financial support. \n\n KASHISH Pride Film Festival is reeling under the impact for shifting global policies and lack of support from many quarters. \n\n You have always supported us over the years, but this year we need a wee bit more. Hope you can accommodate to help us bring these precious stories to the big screen in Mumbai.',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Ways to Support Section
                  _buildSectionTitle('CONTRIBUTE NOW'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'To contribute to KASHISH 2026 Crowdfunding Campaign, please visit:',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Indian Donors Card
                        _buildContributeCard(
                          context,
                          title: 'Indian Donors',
                          subtitle: 'Donate via Razorpay',
                          icon: Icons.favorite,
                          iconColor: const Color(0xFF4C75F2),
                          borderColor: const Color(0xFF4C75F2).withOpacity(0.3),
                          backgroundColor: const Color(
                            0xFF4C75F2,
                          ).withOpacity(0.1),
                          trailing: const Icon(
                            Icons.open_in_new,
                            color: Color(0xFF4C75F2),
                            size: 20,
                          ),
                          onTap: () => _launchUrl(
                            'https://pages.razorpay.com/KASHISH2026',
                          ),
                        ),
                        const SizedBox(height: 16),
                        // International Donors Card
                        _buildContributeCard(
                          context,
                          title: 'International Donors',
                          subtitle: 'PayPal: solaris.pictures.india@gmail.com',
                          extraSubtitle: 'Or use the Razorpay link above',
                          icon: Icons.favorite,
                          iconColor: const Color(0xFF9C4181),
                          borderColor: const Color(0xFF9C4181).withOpacity(0.3),
                          backgroundColor: const Color(
                            0xFF9C4181,
                          ).withOpacity(0.1),
                          trailing: const Icon(
                            Icons.open_in_new,
                            color: Color(0xFF9C4181),
                            size: 20,
                          ),
                          onTap: () => _launchUrl(
                            'https://www.paypal.com/ncp/payment/TBM36X5GHJHFU',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Rewards & Recognition Section
                  _buildSectionTitle('REWARDS & RECOGNITION'),
                  _buildTierCard(
                    icon: Icons.favorite_outline,
                    iconColor: Color(0xFF51A2FF),
                    title: 'BELIEVER',
                    amount: '₹3,000',
                    gradient: [
                      const Color(0xFF51A2FF).withOpacity(0.1),
                      const Color(0xFF00D3F3).withOpacity(0.1),
                    ],
                    rewards: [
                      '1 Full-Festival Pass for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" in festival catalog, on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'You will receive an email with discount code for one FREE registration to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.card_giftcard,
                    iconColor: Color(0xFFFFB900),
                    title: 'BUDDY',
                    amount: '₹5,000',
                    gradient: [
                      const Color(0xFFFFB900).withOpacity(0.1),
                      const Color(0xFFFDC700).withOpacity(0.1),
                    ],
                    rewards: [
                      '1 KASHISH 2026 T-Shirt',
                      '1 Full-Festival Pass for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" in festival catalog, on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'Your T-shirt can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for one FREE registration to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.star_outline,
                    iconColor: Color(0xFFFB64B6),
                    title: 'ALLY',
                    amount: '₹7,500',
                    gradient: [
                      const Color(0xFFFB64B6).withOpacity(0.1),
                      const Color(0xFFC27AFF).withOpacity(0.1),
                    ],
                    rewards: [
                      '1 PRIORITY PASS for KASHISH 2026 physical event',
                      '1 KASHISH 2026 T-Shirt',
                      '1 Full-Festival Pass for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" in festival catalog, on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'Your Festival Pass will have a Priority Lanyard allowing you access to Priority queue',
                      'Your T-shirt can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for one FREE registration to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.redeem,
                    iconColor: Color(0xFF05DF72),
                    title: 'FRIEND',
                    amount: '₹10,000',
                    gradient: [
                      const Color(0xFF05DF72).withOpacity(0.1),
                      const Color(0xFF00D492).withOpacity(0.1),
                    ],
                    rewards: [
                      '1 COFFEE MUG',
                      '1 PRIORITY PASS for KASHISH 2026 physical event',
                      '1 KASHISH 2026 T-Shirt',
                      '1 Full-Festival Pass for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" in festival catalog, on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'Your Festival Pass will have a Priority Lanyard allowing you access to Priority queue',
                      'Your T-shirt & Coffee Mug can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for one FREE registration to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.auto_awesome,
                    iconColor: Color(0xFF51A2FF),
                    title: 'WELL WISHER',
                    amount: '₹15,000',
                    gradient: [
                      const Color(0xFF2B7FFF).withOpacity(0.1),
                      const Color(0xFF615FFF).withOpacity(0.1),
                    ],
                    rewards: [
                      '1 OPENING NIGHT COCKTAILS INVITE',
                      '1 Coffee Mug',
                      '1 Priority Pass',
                      '1 Full-Festival Pass for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'You will receive an email with 1 Opening Night Cocktail invite',
                      'Your Festival Pass will have a Priority Lanyard allowing you access to Priority queue',
                      'Your T-shirt & Coffee Mug can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for 1 FREE registration to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.workspace_premium,
                    iconColor: Color(0xFFFF8904),
                    title: 'TWOSOME',
                    amount: '₹30,000',
                    gradient: [
                      const Color(0xFFFF8904).withOpacity(0.1),
                      const Color(0xFFFE9A00).withOpacity(0.1),
                    ],
                    rewards: [
                      '2 OPENING NIGHT COCKTAILS INVITES',
                      '2 Coffee Mugs',
                      '1 PRIORITY PASS for KASHISH 2026 physical event',
                      '2 KASHISH 2026 T-Shirts',
                      '2 Full-Festival Passes for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'You will receive an email with 2 Opening Night Cocktail invites',
                      'Your Festival Pass will have a Priority Lanyard allowing you access to Priority queue',
                      'Your T-shirts & Coffee Mugs can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for 2 FREE registrations to attend KASHISH 2026 physical event',
                    ],
                  ),
                  _buildTierCard(
                    icon: Icons.military_tech,
                    iconColor: Color(0xFFC27AFF),
                    title: 'TORCHBEARER',
                    amount: '₹1,00,000',
                    gradient: [
                      const Color(0xFFAD46FF).withOpacity(0.1),
                      const Color(0xFFF6339A).withOpacity(0.1),
                    ],
                    rewards: [
                      'You will RECEIVE AN INVITE FOR A TETE-A-TETE with the festival team',
                      'You will be called on stage to SPEAK BEFORE A PROGRAM',
                      'Your company/personal CINEMA SLIDE projected before a program',
                      'You will receive 2 Invites to NETWORKING BRUNCH with industry professionals',
                      '2 OPENING NIGHT COCKTAILS INVITES',
                      '2 PRIORITY PASSES for KASHISH 2026 physical event',
                      '2 KASHISH 2026 T-Shirts',
                      '2 Full-Festival Passes for KASHISH 2026 physical event',
                      'Acknowledgement as "Friends of KASHISH" in festival catalog, on website and social media shoutout (You can choose to remain Anonymous)',
                    ],
                    delivery: [
                      'You will receive an email regarding the date, time and venue of the Networking Brunch',
                      'You will receive an email with the name of the program in which the Cinema Slide with your name will be included, and we will invite you on stage to speak before the program',
                      'You will receive an email with 2 Opening Night Cocktail invites',
                      'Your Festival Pass will have a Priority Lanyard allowing you access to Priority queue',
                      'Your T-shirt can be collected between June 4-7th (2:00 pm to 8:00 pm) at KASHISH Stall at Liberty Cinema',
                      'You will receive an email with discount code for 2 FREE registrations to attend KASHISH 2026 physical event',
                    ],
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle('CONTRIBUTE NOW'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'To contribute to KASHISH 2026 Crowdfunding Campaign, please visit:',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Indian Donors Card
                        _buildContributeCard(
                          context,
                          title: 'Indian Donors',
                          subtitle: 'Donate via Razorpay',
                          icon: Icons.favorite,
                          iconColor: const Color(0xFF4C75F2),
                          borderColor: const Color(0xFF4C75F2).withOpacity(0.3),
                          backgroundColor: const Color(
                            0xFF4C75F2,
                          ).withOpacity(0.1),
                          trailing: const Icon(
                            Icons.open_in_new,
                            color: Color(0xFF4C75F2),
                            size: 20,
                          ),
                          onTap: () => _launchUrl(
                            'https://pages.razorpay.com/KASHISH2026',
                          ),
                        ),
                        const SizedBox(height: 16),
                        // International Donors Card
                        _buildContributeCard(
                          context,
                          title: 'International Donors',
                          subtitle: 'PayPal: solaris.pictures.india@gmail.com',
                          extraSubtitle: 'Or use the Razorpay link above',
                          icon: Icons.favorite,
                          iconColor: const Color(0xFF9C4181),
                          borderColor: const Color(0xFF9C4181).withOpacity(0.3),
                          backgroundColor: const Color(
                            0xFF9C4181,
                          ).withOpacity(0.1),
                          trailing: const Icon(
                            Icons.open_in_new,
                            color: Color(0xFF9C4181),
                            size: 20,
                          ),
                          onTap: () => _launchUrl(
                            'https://www.paypal.com/ncp/payment/TBM36X5GHJHFU',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 15,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSupportOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D263B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.3)),
        ],
      ),
    );
  }

  Widget _buildTierCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String amount,
    required List<Color> gradient,
    required List<String> rewards,
    required List<String> delivery,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient.first.withOpacity(0.2),
            blurRadius: 0,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      amount,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider
          Container(
            height: 1,
            width: double.infinity,
            color: Colors.white.withOpacity(0.1),
          ),

          // Details Section
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Rewards
                const Text(
                  'REWARDS:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                ...rewards.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0419D),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Delivery
                const Text(
                  'DELIVERY:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                ...delivery.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0419D),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildContributeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    String? extraSubtitle,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
    required Color backgroundColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                  if (extraSubtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      extraSubtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}
