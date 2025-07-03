import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _headerTextAnimation;
  late Animation<double> _formAnimation;
  late Animation<double> _buttonAnimation;
  late Animation<Color?> _bgColorAnimation;
  
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _bgColorAnimation = ColorTween(
      begin: Color(0xFF121212), // Stadium night
      end: Color(0xFF121212),    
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
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (_emailController.text.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('Please enter your email'),
      //     backgroundColor: Colors.yellow,
      //     behavior: SnackBarBehavior.floating,
      //     shape: StadiumBorder(),
      //     margin: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      //   ),
      // );
      return;
    }

    setState(() => _isLoading = true);
    
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() => _isLoading = false);
    
    if (mounted) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('Password reset link sent to your email'),
      //     backgroundColor: Colors.green,
      //     behavior: SnackBarBehavior.floating,
      //     shape: StadiumBorder(),
      //     margin: EdgeInsets.symmetric(vertical: 20, horizontal: 40),
      //   ),
      // );
      Navigator.pop(context);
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
                            Icon(
                              Icons.sports_soccer,
                              size: 60,
                              color: Colors.white,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Enter your email to reset your password',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 40),

                      // Email Form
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
                          child: Material(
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
                                    // keyboardType: TextInputType.emailAddress,
                                  )),
                                  SizedBox(height: 24),
                                  FadeTransition(
                                    opacity: _buttonAnimation,
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _resetPassword,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Color(0xFFFFD700), // Yellow like referee card
                                        foregroundColor: Colors.black,
                                        shape: StadiumBorder(),
                                        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                                        elevation: 4,
                                      ),
                                      child: _isLoading
                                          ? SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.black,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              'SEND RESET LINK',
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1.2,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Back to Sign In',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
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
      },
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