import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              height: 80,
              decoration: const BoxDecoration(
                color: AppConstants.primaryColor,
              ),
              child: Row(
                children: [
                  // Back Button
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  // Title
                  const Expanded(
                    child: Text(
                      'ABOUT THIS APP',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Spacer to center the title
                  const SizedBox(width: 48),
                ],
              ),
            ),
            
            // Main Content - Fixed layout that scales to screen
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  children: [
                    // Main Illustration - Takes up significant space (30-35% of screen)
                    Expanded(
                      flex: 35,
                      child: Center(
                        child: SizedBox(
                          width: 280, // Adjust this value to change image width
                          height: 200, // Adjust this value to change image height
                          child: Image.asset(
                            'assets/images/Group 65.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    
                    // Text Content - Proportional spacing
                    Expanded(
                      flex: 50,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // First Paragraph
                            const Text(
                              'DigiPometry is more than just a measurement tool.',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1D3557),
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            
                            const SizedBox(height: 8),
                            
                            const Text(
                              "It's part of a vision for better, more equitable healthcare. Developed by the R&D Engineering Team at Elitech Technovision, this app is designed to provide accurate, contactless height assessment for all ages, from infants to the elderly.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1D3557),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            
                            const SizedBox(height: 8),
                            
                            const Text(
                              "Connected with our custom-built PTB-Digi Stadiometer, DigiPometry transforms any phone or tablet into a powerful anthropometry system — helping health workers, educators, and families monitor growth and well-being wherever they are.",
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1D3557),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            
                            const SizedBox(height: 12),
                            
                            // Global Goals Section
                            const Text(
                              'This project is proudly aligned with global goals for:',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1D3557),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Global Goals Cards - Proportional height
                            Expanded(
                              flex: 25,
                              child: Center(
                                child: SizedBox(
                                  width: 220, // Adjust this value to change image width
                                  height: 120, // Adjust this value to change image height
                                  child: Image.asset(
                                    'assets/images/Group 60.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Closing Statement
                            const Text(
                              'By bridging technology and public health, we aim to bring precise, dignified care to more people',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1D3557),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Company Logo - Fixed height at bottom (15% of screen)
                    Expanded(
                      flex: 15,
                      child: Center(
                        child: SizedBox(
                          width: 180, // Adjust this value to change image width
                          height: 60, // Adjust this value to change image height
                          child: Image.asset(
                            'assets/images/Logo4 1.png',
                            fit: BoxFit.contain,
                          ),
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
    );
  }
}
