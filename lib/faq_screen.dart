import 'package:flutter/material.dart';
import 'constant/app_assets.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF140F26),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Frequently Asked Questions',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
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
                  const Padding(
                    padding: EdgeInsets.only(bottom: 24.0),
                    child: Text(
                      'FAQs about Audience Award for Best First Feature',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                  ),
            _buildFaqItem(
              '1. What is the KASHISH Audience Award for Best First Feature?',
              'Introduced at the 17th edition of KASHISH, the Audience Award for Best First Feature celebrates debut filmmakers whose stories create a meaningful connection with viewers at the festival. Unlike the other award categories decided by a jury, this award places the choice directly in the hands of the KASHISH audience, recognising the film that leaves the strongest impact on them.',
            ),
            _buildFaqItem(
              '2. Which films are eligible for this award?',
              'All feature-length debut films completed after January 1, 2025 programmed at KASHISH 2026 are eligible for the Audience Award, including both narrative and documentary films.\n\nThis year, a total of 13 first feature films have been nominated for the Audience Award.',
            ),
            _buildFaqItem(
              '3. Where can I download the KASHISH App? Is it compatible with both Android and iPhones?',
              'The KASHISH App can be downloaded from the respective app stores.\n\nYes, the app is compatible with both Android and iOS devices.',
            ),
            _buildFaqItem(
              '4. How do I log into the app for voting?',
              'You must log into the KASHISH App using your registered mobile number. An OTP will be sent to your phone for verification.\nYour registered mobile number will serve as your unique voting identity.',
            ),
            _buildFaqItem(
              '5. How do I vote for a film?',
              'At the end of each eligible screening, a unique QR code will be displayed on screen for approximately 5 minutes. Scan the QR code through the KASHISH App with the Scanner Icon on the right-hand top of the APP to access the voting page for that specific film and submit your vote.',
            ),
            _buildFaqItem(
              '6. When will voting open for a film?',
              'Voting for a film will open only after its first screening at KASHISH. Repeat screenings, if any, will not have audience voting.',
            ),
            _buildFaqItem(
              '7. How does the voting system work?',
              'Each film can be voted on using a 5-star scale:\n\n★ = Lowest rating\n★★★★★ = Highest rating',
            ),
            _buildFaqItem(
              '8. Can I vote for more than one film?',
              'Yes. You may vote for one or more nominated films. However, you can vote only once for each film.',
            ),
            _buildFaqItem(
              '9. What happens if I vote for the same film multiple times?',
              'If multiple votes are submitted for the same film from the same mobile number, only the latest vote will be considered.',
            ),
            _buildFaqItem(
              '10. Who can vote?',
              'Only registered festival delegates attending the eligible screening can vote by logging into the KASHISH App through OTP verification.\nKASHISH festival organisers, team members, jury members, and volunteers are not eligible to vote for this award.',
            ),
            _buildFaqItem(
              '11. How will the winner be decided?',
              'The winner will be determined based on the highest average audience rating received through the voting process.\nThere will be one overall winner selected from all nominated debut feature films, across both narrative and documentary categories.',
            ),
            _buildFaqItem(
              '12. What does the winner receive?',
              'The director of the winning film will receive the KASHISH Butterfly Trophy at the festival\'s Awards Ceremony on Sunday, June 7.\nThere is no cash prize associated with this award.',
            ),
            const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            answer,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
