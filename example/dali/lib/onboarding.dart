import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:dali/l.dart';




class FootballARApp extends StatelessWidget {
  const FootballARApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Football AR Experience',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF0A0E21),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const OnboardingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}



class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IntroductionScreen(
        pages: [
          _buildPage(
            title: "Experience Football in AR",
            body: "Bring the stadium to your living room with augmented reality",
            lottieAsset: 'twoo.json',
            bgColor: const Color(0xFF1A237E),
          ),
          _buildPage(
            title: "Virtual Match Analysis",
            body: "Analyze player positions and tactics in real-time 3D",
            lottieAsset: 'three.json',
            bgColor: const Color(0xFF01579B),
          ),
          _buildPage(
            title: "Interactive Training",
            body: "Practice skills with virtual players and targets",
            lottieAsset: 'fourr.json',
            bgColor: const Color(0xFF004D40),
          ),
        ],
        showSkipButton: true,
        skip: Text("Skip", style: GoogleFonts.poppins(
          color: Colors.white70,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        )),
        next: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: Colors.green[700],
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.greenAccent.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: const Icon(Icons.arrow_forward, color: Colors.white),
        ),
        done: Text("Start", style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        )),
        onDone: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        dotsDecorator: DotsDecorator(
          size: const Size.square(10.0),
          activeSize: const Size(20.0, 10.0),
          activeColor: Colors.greenAccent,
          color: Colors.grey,
          spacing: const EdgeInsets.symmetric(horizontal: 3.0),
          activeShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
        ),
        globalBackgroundColor: const Color(0xFF0A0E21),
      ),
    );
  }

  PageViewModel _buildPage({
    required String title,
    required String body,
    required String lottieAsset,
    required Color bgColor,
  }) {
    return PageViewModel(
      title: title,
      body: body,
      decoration: PageDecoration(
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        bodyTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          color: Colors.white.withOpacity(0.8),
        ),
        imagePadding: const EdgeInsets.only(top: 40),
        contentMargin: const EdgeInsets.symmetric(horizontal: 20),
      ),
      image: Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Lottie.asset(
          lottieAsset,
          width: 300,
          height: 300,
          fit: BoxFit.contain,
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Container(
          height: 5,
          width: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [bgColor, Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }
}


