


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:food_donate/Auth/login_Screen.dart';
import 'package:food_donate/Auth/signUp_screen.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Tailwind Color: #38a169
    const Color primaryGreen = Color(0xFF38A169);

    return Scaffold(
      body: Stack(
        children: [
          // 1. Background Image
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                // Using a placeholder food/nature image since the original URL was private
                image: NetworkImage(
                    "https://i.pinimg.com/736x/d3/f8/d1/d3f8d17ac000d32e8b458fa45ef10ba7.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 2. Black Overlay (bg-black/30)
          Container(
            color: Colors.black.withOpacity(0.3),
          ),

          // 3. Content Layer
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                children: [
                  // Spacer to push content towards center/bottom interaction
                  const Spacer(flex: 1),

                  // Center Content (Icon + Title + Subtitle)
                  Column(
                    children: [
                      const Icon(
                        Icons.recycling,
                        color: Colors.white,
                        size: 80,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'FoodConnect',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800, // ExtraBold
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Give food a second chance. Share. Reduce. Connect.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 1),

                  // Bottom Buttons Section
                  SizedBox(
                    width: double.infinity,
                    // ConstrainedBox handles 'max-w-sm' behavior
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 380),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // "Donate Food" Button (White BG, Green Text)
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context)=>const DonorSignUpScreen()));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: primaryGreen,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 4,
                              ),
                              child: const Text(
                                'Donate Food',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // "Find Food" Button (Transparent BG, White Border)
                            OutlinedButton(
                              onPressed: () {
                                //Navigator.pushNamed(context, OtpVerificationScreen.routeName,arguments: _emailController.text);

                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white, width: 2),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Find Food',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Sign In Text
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, DonorLoginScreen.routeName);
                    },
                    child: const Text(
                      'Already have an account? Sign In',
                      style: TextStyle(
                        color: Colors.white, // text-white/80 approximated
                        fontSize: 16,
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
