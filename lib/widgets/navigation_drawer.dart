import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';

class AppNavigationDrawer extends StatelessWidget {
  final Animation<double> slideAnimation;
  final VoidCallback onCloseDrawer;

  const AppNavigationDrawer({
    super.key,
    required this.slideAnimation,
    required this.onCloseDrawer,
  });

  // Method to open web page
  Future<void> _openPurchasePage(BuildContext context) async {
    const url = 'https://elitech.id/index.html'; // Shopping URL
    final uri = Uri.parse(url);
    
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Show error message to user
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open the purchase page. Please check your internet connection.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Show error message to user
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening purchase page: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Row(
                  children: [
                    // Icon without background circle
                    Icon(
                      icon,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Divider line
        if (showDivider)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            height: 1,
            color: Colors.white.withValues(alpha: 0.2),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: slideAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(slideAnimation.value * MediaQuery.of(context).size.width * 0.7, 0),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.7,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1D3557),
                  AppConstants.secondaryColor,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                // Header with Enlarged Logo Only
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 70, 24, 20),
                  child: Center(
                    child: Image.asset(
                      'assets/images/DG LOGO.png',
                      height: 180, // Enlarged height
                      width: 350,  // Enlarged width
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                
                // Menu Items
                Expanded(
                  child: Column(
                    children: [
                      _buildDrawerItem(
                        icon: Icons.person_outline,
                        title: 'PERSONAL INFORMATION',
                        subtitle: 'Update personal details',
                        onTap: () {
                          Navigator.of(context).pushNamed('/personal-info', arguments: {'edit': true});
                          onCloseDrawer();
                        },
                      ),
                      _buildDrawerItem(
                        icon: Icons.straighten,
                        title: 'Measurement Data',
                        subtitle: 'View saved measurements',
                        onTap: () {
                          Navigator.of(context).pushNamed('/measurement-data');
                          onCloseDrawer();
                        },
                      ),
                      _buildDrawerItem(
                        icon: Icons.show_chart,
                        title: 'Growth Chart',
                        subtitle: 'Monitor your growth',
                        onTap: () {
                          Navigator.of(context).pushNamed('/growth-chart');
                          onCloseDrawer();
                        },
                      ),
                      _buildDrawerItem(
                        icon: Icons.info_outline,
                        title: 'About this App',
                        subtitle: 'Discover about Digipometry',
                        onTap: () {
                          Navigator.of(context).pushNamed('/about');
                          onCloseDrawer();
                        },
                      ),
                      _buildDrawerItem(
                        icon: Icons.shopping_bag_outlined,
                        title: 'Purchase Devices',
                        subtitle: 'Get a Stadiometer',
                        onTap: () {
                          _openPurchasePage(context);
                          onCloseDrawer();
                        },
                        showDivider: false, // No divider after the last item
                      ),
                    ],
                  ),
                ),
                
                // Close Button
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 80),
                  child: Center(
                    child: GestureDetector(
                      onTap: onCloseDrawer,
                      child: const Text(
                        '✕',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
