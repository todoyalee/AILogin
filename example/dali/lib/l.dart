import 'package:flutter/material.dart';
// import 'package:dali/design_course/home_design_course.dart';
import 'package:dali/f.dart';
import 'package:dali/s.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:dali/design_course/home_design_course.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>    with TickerProviderStateMixin { // ✅ Supports multiple controllers

  late AnimationController _controller;
  late Animation<double> _headerTextAnimation;
  late Animation<double> _formAnimation;
  late Animation<double> _buttonAnimation;
  late Animation<Color?> _bgColorAnimation;
  bool _isPasswordVisible = false;

  final TextEditingController _emailController = TextEditingController();
  late AnimationController _ballController;
late Animation<double> _bounceAnimation;
late Animation<double> _spinAnimation;

  final TextEditingController _passwordController = TextEditingController();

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
      end: Color(0xFF1E5631),   //  // Grass green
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

  void _login() {
    if (_emailController.text == 'dali@gmail.com' && 
        _passwordController.text == 'dali') {
      Navigator.push(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 1000),
          pageBuilder: (context, animation, secondaryAnimation) => 
              // FootballMatchHomeScreen(),
              FootballMatchHomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(0.0, 0.5),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                )),
                child: child,
              ),
            );
          },
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invalid credentials'),
          backgroundColor: Colors.blueGrey,
          behavior: SnackBarBehavior.floating,
          shape: StadiumBorder(),
          margin: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
        ),
      );
    }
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
                        Color(0xFF0055A4).withOpacity(0.4),
                        Color(0xFFDA291C).withOpacity(0.4),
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
                            SizedBox(height: 8),
                            // Text(
                            //   'Sign in to continue your analysis',
                            //   style: TextStyle(
                            //     fontSize: 16,
                            //     color: Colors.white.withOpacity(0.8),
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),

                      // Login Form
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
                          child: _buildLoginForm(),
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

  Widget _buildLoginForm() {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(16),
      color: Colors.white.withOpacity(0.9),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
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
              controller: _passwordController,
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ForgotPasswordScreen()),
                  );
                },
                child: Text(
                  'Forgot Password?',
                  style: TextStyle(color: Color(0xFF2E8B57)),
                ),
              ),
            ),
            SizedBox(height: 24),
            FadeTransition(
              opacity: _buttonAnimation,
              child: ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFFD700), // Yellow like referee card
                  foregroundColor: Colors.black,
                  shape: StadiumBorder(),
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  elevation: 4,
                ),
                child: Text(
                  'SIGN IN',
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
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) =>  SignUpScreen()),
                );
              },
              child: RichText(
                text: TextSpan(
                  text: "Don't have an account? ",
                  style: TextStyle(color: Colors.black54),
                  children: [
                    TextSpan(
                      text: 'Sign Up',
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