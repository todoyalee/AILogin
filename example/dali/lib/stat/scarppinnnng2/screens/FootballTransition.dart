import 'package:flutter/material.dart';
import 'dart:math';

class FootballTransition extends PageRouteBuilder {
  final Widget page;
  
  FootballTransition({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 2000),
          reverseTransitionDuration: const Duration(milliseconds: 2000),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) {
            // Football animation curve (bounce effect)
            final curve = ElasticOutCurve(0.7);
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: curve,
            );
            
            // Football trajectory
            final ballAnimation = Tween<double>(begin: 0.0, end: 1.0)
                .animate(curvedAnimation);
            
            // Football scale
            final scaleAnimation = Tween<double>(begin: 0.5, end: 20.0)
                .animate(curvedAnimation);
            
            // Football rotation
            final rotationAnimation = Tween<double>(begin: 0.0, end: 2 * pi)
                .animate(curvedAnimation);
            
            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                // Calculate football position
                final screenHeight = MediaQuery.of(context).size.height;
                final screenWidth = MediaQuery.of(context).size.width;
                
                // Parabolic trajectory (football path)
                final ballY = screenHeight * (1 - ballAnimation.value);
                final ballX = screenWidth * 0.5 + 
                    sin(pi * ballAnimation.value) * screenWidth * 0.3;
                
                return Stack(
                  children: [
                    // New screen content (fade in)
                    Opacity(
                      opacity: max(0, ballAnimation.value - 0.5) * 2,
                      child: Transform.scale(
                        scale: min(1.0, max(0, ballAnimation.value - 0.3) * 1.4),
                        child: child,
                      ),
                    ),
                    
                    // Football animation
                    if (ballAnimation.value < 0.9)
                      Positioned(
                        top: ballY - 30,
                        left: ballX - 30,
                        child: Transform.rotate(
                          angle: rotationAnimation.value,
                          child: Transform.scale(
                            scale: scaleAnimation.value,
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 5),
                                  )
                                ],
                              ),
                              child: const Icon(
                                Icons.sports_soccer,
                                size: 60,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    
                    // Grass effect at bottom
                    if (ballAnimation.value > 0.7)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 50 * (1 - ballAnimation.value),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.green[700]!,
                                Colors.green[900]!,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 10,
                              )
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        );
}