import 'package:flutter/material.dart';
import 'package:dali/l.dart' ;
 import 'package:animated_text_kit/animated_text_kit.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({Key? key}) : super(key: key);

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>with TickerProviderStateMixin { // ✅ Sup
  late AnimationController _controller;
  late Animation<double> _headerTextAnimation;
  late Animation<double> _formAnimation;
  late Animation<double> _buttonAnimation;
  late Animation<Color?> _bgColorAnimation;
   late AnimationController _ballController;
late Animation<double> _bounceAnimation;
late Animation<double> _spinAnimation;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    
     _ballController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);
  
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _bounceAnimation = Tween<double>(begin: 0, end: -30).animate(
    CurvedAnimation(
      parent: _ballController,
      curve: Curves.easeInOut,
    ),
  );
  
  // Spinning effect (rotates the ball)
  _spinAnimation = Tween<double>(begin: 0, end: 2).animate(
    CurvedAnimation(
      parent: _ballController,
      curve: Curves.linear,
    ),
  );


    _bgColorAnimation = ColorTween(
      begin: Color(0xFF121212), // Stadium night
      end: Color(0xFF1E5631),   // Grass green
    ).animate(_controller);

    _headerTextAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _formAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOut),
      ),
    );

    _buttonAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgColorAnimation.value,
          body: Stack(
            children: [
              // Stadium background elements
              Positioned.fill(
                child: CustomPaint(
                  painter: _PitchLinesPainter(
                    animationValue: _controller.value,
                  ),
                ),
              ),
              
              // Subtle team color overlay
              Positioned(
                bottom: 0,
                child: Container(
                  height: 100,
                  width: MediaQuery.of(context).size.width,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        // Color(0xFF0055A4).withOpacity(0.4),
                        // Color(0xFFDA291C).withOpacity(0.4),
                      ],
                    ),
                  ),
                ),
              ),

              SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  height: MediaQuery.of(context).size.height,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Football-themed header
                      ScaleTransition(
                        scale: _headerTextAnimation,
                        child: Column(
                          children: [
                            AnimatedBuilder(
  animation: _ballController,
  builder: (context, child) {
    return Transform.translate(
      offset: Offset(0, _bounceAnimation.value),
      child: Transform.rotate(
        angle: _spinAnimation.value * 3.14, // 3.14 radians = 180 degrees
        child: Icon(
          Icons.sports_soccer,
          size: 60,
          color: Colors.white,
        ),
      ),
    );
  },
),
                            SizedBox(height: 16),
                            Text(
                              'Join The Squad',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 8),
                             DefaultTextStyle(
  style: const TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: Colors.white,
    letterSpacing: 1.5,
    shadows: [
      Shadow(
        blurRadius: 6.0,
        color: Colors.black54,
        offset: Offset(2, 2),
      ),
    ],
  ),
  child: AnimatedTextKit(
                            repeatForever: true,
                            animatedTexts: [
                              TypewriterAnimatedText("Wlcome back ⚽",textStyle: TextStyle(color: Colors.white)),
                              TypewriterAnimatedText("Train like a champion 🏆",textStyle: TextStyle(color: Colors.white)),
                              TypewriterAnimatedText("Match day starts now! 🔥",textStyle: TextStyle(color: Colors.white)),
                            ],
                          ),
                    ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),

                      // Registration Form
                      FadeTransition(
                        opacity: _formAnimation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: Offset(0, 0.5),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _controller,
                            curve: Interval(0.2, 0.7, curve: Curves.easeOut),
                          )),
                          child: _buildSignUpForm(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignUpForm() {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white.withOpacity(0.9),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person, color: Color(0xFF2E8B57)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2E8B57), width: 2),
                ),
              )),
            SizedBox(height: 16),
            TextField(
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email, color: Color(0xFF2E8B57)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2E8B57), width: 2),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: !_isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock, color: Color(0xFF2E8B57)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Color(0xFF2E8B57),
                  ),
                  onPressed: () {
                    setState(() => _isPasswordVisible = !_isPasswordVisible);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2E8B57), width: 2),
                ),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              obscureText: !_isConfirmPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Confirm Password',
                prefixIcon: Icon(Icons.lock_outline, color: Color(0xFF2E8B57)),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                    color: Color(0xFF2E8B57)), onPressed: () { 
                                          setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible);

                     },
                  ),
                  border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF2E8B57), width: 2),
                ),
                ),
                
              ),
            
            SizedBox(height: 24),
            FadeTransition(
              opacity: _buttonAnimation,
              child: ElevatedButton(
                onPressed: () {
                  // Handle sign up logic
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFFD700), // Yellow like referee card
                  foregroundColor: Colors.black,
                  shape: StadiumBorder(),
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  elevation: 4,
                ),
                child: Text(
                  'JOIN NOW',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
            TextButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
              child: RichText(
                text: TextSpan(
                  text: "Already have an account? ",
                  style: TextStyle(color: Colors.black54),
                  children: [
                    TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        color: Color(0xFF0055A4), // Team blue
                        fontWeight: FontWeight.bold,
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

class _PitchLinesPainter extends CustomPainter {
  final double animationValue;

  _PitchLinesPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1 * animationValue)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw penalty area
    final penaltyArea = Path()
      ..addRect(Rect.fromPoints(
        Offset(size.width * 0.2, size.height * 0.7),
        Offset(size.width * 0.8, size.height * 0.9),
      ));
    
    // Draw center circle
    canvas.drawCircle(
      Offset(size.width/2, size.height/2),
      60 * animationValue,
      paint,
    );

    // Draw halfway line
    canvas.drawLine(
      Offset(size.width/2, 0),
      Offset(size.width/2, size.height),
      paint,
    );

    // Draw penalty area
    canvas.drawPath(penaltyArea, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}