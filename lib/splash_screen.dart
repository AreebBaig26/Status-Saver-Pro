// Change the home in StatusSaverApp to:
import 'package:flutter/material.dart';
import 'package:status_saver_pro/main.dart';

// home: const SplashScreen(),

// ADD THIS CLASS AT THE BOTTOM OF YOUR FILE
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    // Navigate to Home after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const StatusHomePage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121B22), // WhatsApp Dark Background
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Use an Icon or Image.asset('assets/logo.png')
              const Icon(
                Icons.download_for_offline,
                size: 100,
                color: Color(0xFF25D366),
              ),
              const SizedBox(height: 20),
              const Text(
                "Status Saver Pro",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text('     Created by\nMirza Areeb Baig'),
              // CircularProgressIndicator(
              //   color: Color(0xFF25D366),
              //   strokeWidth: 2,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}