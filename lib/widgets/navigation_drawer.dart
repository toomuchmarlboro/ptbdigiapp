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
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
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
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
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
              color: AppConstants.primaryColor,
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
                // Header with Logo and App Name
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Logo Placeholder
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: const Center(
                          child: Text(
                            'i+D',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1D3557),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'DIGIPOMETRY',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Measurement App',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Menu Items
                Expanded(
                  child: Column(
                    children: [
                      _buildDrawerItem(
                        icon: Icons.person,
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
                        icon: Icons.info,
                        title: 'About this App',
                        subtitle: 'Discover about Digipometry',
                        onTap: () {
                          Navigator.of(context).pushNamed('/about');
                          onCloseDrawer();
                        },
                      ),
                      _buildDrawerItem(
                        icon: Icons.shopping_bag,
                        title: 'Purchase Devices',
                        subtitle: 'Get a Stadiometer',
                        onTap: () {
                          _openPurchasePage(context);
                          onCloseDrawer();
                        },
                      ),
                    ],
                  ),
                ),
                
                // Close Button
                Container(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: GestureDetector(
                      onTap: onCloseDrawer,
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 24,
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
