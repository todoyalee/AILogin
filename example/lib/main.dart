import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter_login/flutter_login.dart';
import 'constants.dart';
import 'custom_route.dart';
import 'dashboard_screen.dart';
import 'users.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:lottie/lottie.dart';

class LoginScreen extends StatelessWidget {
  static const routeName = '/auth';

  const LoginScreen({super.key});

  Duration get loginTime => Duration(milliseconds: timeDilation.ceil() * 2250);

  Future<String?> _loginUser(LoginData data, BuildContext context) async {
    // Show Lottie animation
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Lottie.asset(
            'assets/lottie.json', // Replace with your Lottie file path
            width: 200,
            height: 200,
            fit: BoxFit.contain,
          ),
        );
      },
    );

    await Future.delayed(loginTime);

    // Close the animation dialog
    Navigator.of(context).pop();

    if (!mockUsers.containsKey(data.name)) {
      return 'User not exists';
    }
    if (mockUsers[data.name] != data.password) {
      return 'Password does not match';
    }
    return null;
  }

  // ... keep all other existing methods exactly the same ...

  @override
  Widget build(BuildContext context) {
    return FlutterLogin(
      title: Constants.appName,
      // ... keep all other existing FlutterLogin parameters the same ...
      
      // Only modify these two parts:
      onLogin: (loginData) {
        debugPrint('Login info');
        debugPrint('Name: ${loginData.name}');
        debugPrint('Password: ${loginData.password}');
        return _loginUser(loginData, context); // Pass context here
      },
      
      onSubmitAnimationCompleted: () {
        Navigator.of(context).pushReplacement(
          FadePageRoute(
            builder: (context) => const DashboardScreen(),
          ),
        );
      }, onRecoverPassword: (String ) {  },
      
      // ... keep all other existing FlutterLogin parameters the same ...
    );
  }
}

// Keep the IntroWidget class exactly the same
class IntroWidget extends StatelessWidget {
  const IntroWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: "Login ",
              ),
              TextSpan(
                text: "",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          textAlign: TextAlign.justify,
        ),
        Row(
          children: <Widget>[
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(""),
            ),
            Expanded(child: Divider()),
          ],
        ),
      ],
    );
  }
}