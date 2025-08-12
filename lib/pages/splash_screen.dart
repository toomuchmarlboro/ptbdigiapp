import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _popupController;
  late Animation<double> _logoAnimation;
  late Animation<double> _popupAnimation;
  bool _showPopup = false;

  @override
  void initState() {
    super.initState();
    
    // Logo animation controller - for shifting up and rescaling
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    // Popup animation controller - for fade in
    _popupController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Logo animation - shifts up and scales down
    _logoAnimation = Tween<double>(
      begin: 1.0,
      end: 0.7,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutCubic,
    ));

    // Popup animation - fades in
    _popupAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _popupController,
      curve: Curves.easeOutCubic,
    ));
  }

  void _showWelcomePopup() {
    setState(() {
      _showPopup = true;
    });
    _logoController.forward();
    _popupController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _popupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _showWelcomePopup,
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.5,
              colors: [
                Color(0xFF457B9D), // Lighter blue in center
                Color(0xFF1D3557), // Darker blue at edges
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Main content
                Column(
                  children: [
                    // Top spacer
                    const Spacer(flex: 2),
                    
                    // Main logo, app name, and tagline from image 9.png
                    AnimatedBuilder(
                      animation: _logoAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, -550 * (1 - _logoAnimation.value)),
                          child: Transform.scale(
                            scale: _logoAnimation.value,
                            child: Image.asset(
                              'assets/images/image 9.png',
                              width: 600,
                              height: 300,
                              fit: BoxFit.contain,
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const Spacer(flex: 2),
                    
                    // Footer section
                    Column(
                      children: [
                        const Text(
                          'made by',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w300,
                            color: Color(0xFFFFFFFF), // Pure white
                            letterSpacing: 1.0,
                            fontFamily: 'Open Sans',
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Company logos
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Elitech.id logo
                            Image.asset(
                              'assets/images/Click Elitech.id-01.png',
                              height: 40,
                              fit: BoxFit.contain,
                            ),
                            
                            // Divider
                            Container(
                              height: 30,
                              width: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 20),
                              color: Colors.white.withOpacity(0.3),
                            ),
                            
                            // SINKO logo
                            Image.asset(
                              'assets/images/sinko putih.png',
                              height: 40,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
                
                // Welcome popup overlay - positioned under the logo
                if (_showPopup)
                  AnimatedBuilder(
                    animation: _popupAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _popupAnimation.value,
                        child: Container(
                          color: Colors.black.withOpacity(0.0),
                          child: Column(
                            children: [
                              // Spacer to push popup down to logo area
                              const Spacer(flex: 11),
                              
                              // Popup positioned under the logo
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Welcome title
                                    const Text(
                                      'Welcome to DigiPometry!',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF000000), // Pure black
                                        fontFamily: 'Open Sans',
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    
                                    const SizedBox(height: 20),
                                    
                                    // Welcome message
                                    RichText(
                                      textAlign: TextAlign.left,
                                      text: const TextSpan(
                                        style: TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                          color: Color(0xFF000000), // Pure black
                                        ),
                                        children: [
                                          TextSpan(
                                            text: "You're all set to begin using DigiPometry! ",
                                            style: TextStyle(
                                              fontFamily: 'Open Sans',
                                              fontWeight: FontWeight.w600, // SemiBold
                                            ),
                                          ),
                                          TextSpan(
                                            text: "To make the most of the app's personalized features, you can start by entering your personal information. Not ready yet? No worries — you can always return and add it later when you're ready.",
                                            style: TextStyle(
                                              fontFamily: 'Open Sans',
                                              fontWeight: FontWeight.w300, // Light
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 30),
                                    
                                    // Buttons row
                                    Row(
                                      children: [
                                        // "I'll add it later" button
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              Navigator.of(context).pushReplacementNamed('/main');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.grey[200],
                                              foregroundColor: const Color(0xFF000000), // Pure black
                                              elevation: 0,
                                              side: BorderSide(
                                                color: Colors.grey[300]!,
                                                width: 1,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                            ),
                                            child: const Text(
                                              "I'll add it later",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Open Sans',
                                              ),
                                            ),
                                          ),
                                        ),
                                        
                                        const SizedBox(width: 16),
                                        
                                        // "Add personal info" button
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () {
                                              // TODO: Navigate to personal info page
                                              Navigator.of(context).pushReplacementNamed('/main');
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF457B9D),
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                            ),
                                            child: const Text(
                                              "Add personal info",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                fontFamily: 'Open Sans',
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              
                              const Spacer(flex: 6),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
