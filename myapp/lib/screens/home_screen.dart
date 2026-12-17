import 'package:flutter/material.dart';
import '../widgets/orbiting_star_text.dart';
import '../widgets/video_library.dart';
import '../widgets/website_footer.dart';
import 'community_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color accentColor = Color(0xFF00A86B);
  static const Color darkColor = Color(0xFF14181C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNavigationBar(context),
            _buildHeroSection(context),
            const VideoLibrary(),
            const WebsiteFooter(),
          ],
        ),
      ),
    );
  }

  // =====================================
  // COMMUNITY BUTTON
  // =====================================

  Widget _buildCommunityButton(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.forum_outlined),
      label: const Text(
        'Ask the Coach',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const CommunityScreen(),
          ),
        );
      },
    );
  }

  // =====================================
  // NAVIGATION BAR
  // =====================================

  Widget _buildNavigationBar(BuildContext context) {
    final bool isMobile =
        MediaQuery.sizeOf(context).width < 900;

    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '600',
          style: TextStyle(
            color: Color(0xFF215E3D),
            fontSize: 36,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -1.5,
          ),
        ),
        const Text(
          'WATTS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -1.5,
          ),
        ),
      ],
    );

    final aiText = OrbitingStarText(
      text: 'AI Powered Performance',
      style: TextStyle(
        color: Colors.white,
        fontSize: isMobile ? 22 : 30,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: -1.5,
      ),
    );

    return Container(
      height: isMobile ? 170 : 80,
      width: double.infinity,
      color: darkColor,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 32,
      ),
      child: isMobile
          ? Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              crossAxisAlignment:
                  CrossAxisAlignment.center,
              children: [
                logo,
                const SizedBox(height: 4),
                aiText,
                const SizedBox(height: 12),
                _buildCommunityButton(context),
              ],
            )
          : Row(
              children: [
                logo,
                const SizedBox(width: 20),
                aiText,

                const Spacer(),

                _buildCommunityButton(context),
              ],
            ),
    );
  }

  // =====================================
  // HERO SECTION
  // =====================================

  Widget _buildHeroSection(BuildContext context) {
    final double screenWidth =
        MediaQuery.sizeOf(context).width;

    final bool isMobile = screenWidth < 700;

    return Container(
      width: double.infinity,
      height: isMobile ? screenWidth * 9 / 16 : 550,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            isMobile
                ? 'assets/images/track_sunrise_mobile.png'
                : 'assets/images/track_sunrise.png',
          ),
          fit: isMobile ? BoxFit.contain : BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
    );
  }
}