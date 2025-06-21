import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dali/lib/dashboard_screen.dart';
import 'package:dali/lib/login_screen.dart';
import 'package:dali/lib/transition_route_observer.dart';
import 'package:dali/one.dart';
import 'package:dali/cube3.dart';
import 'package:dali/Lneurone.dart';

// import 'package:dali/neurone.dart';
// import 'package:dali/maybe.dart';

import 'package:dali/oone.dart';
// import 'package:dali/onboarding.dart';
// import 'package:dali/hope.dart';
// import 'package:dali/hope2.dart';
// import 'package:dali/hope3.dart';
// import 'package:dali/hope4.dart';

// import 'package:dali/subNeurone.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      systemNavigationBarColor:
          SystemUiOverlayStyle.dark.systemNavigationBarColor,
    ),
  );
  // runApp(const MyApp());
  
  // runApp( FootballARApp());

  // runApp( FootballARApp());
    // runApp( NeuronOnboardingApp());
    runApp( FootballARApp());

  
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login Demo',
      theme: ThemeData(
        textSelectionTheme:
            const TextSelectionThemeData(cursorColor: Colors.orange),
        // fontFamily: 'SourceSansPro',
        textTheme: TextTheme(
          displaySmall: const TextStyle(
            fontFamily: 'OpenSans',
            fontSize: 45.0,
            // fontWeight: FontWeight.w400,
            color: Colors.orange,
          ),
          labelLarge: const TextStyle(
            // OpenSans is similar to NotoSans but the uppercases look a bit better IMO
            fontFamily: 'OpenSans',
          ),
          bodySmall: TextStyle(
            fontFamily: 'NotoSans',
            fontSize: 12.0,
            fontWeight: FontWeight.normal,
            color: Colors.deepPurple[300],
          ),
          displayLarge: const TextStyle(fontFamily: 'Quicksand'),
          displayMedium: const TextStyle(fontFamily: 'Quicksand'),
          headlineMedium: const TextStyle(fontFamily: 'Quicksand'),
          headlineSmall: const TextStyle(fontFamily: 'NotoSans'),
          titleLarge: const TextStyle(fontFamily: 'NotoSans'),
          titleMedium: const TextStyle(fontFamily: 'NotoSans'),
          bodyLarge: const TextStyle(fontFamily: 'NotoSans'),
          bodyMedium: const TextStyle(fontFamily: 'NotoSans'),
          titleSmall: const TextStyle(fontFamily: 'NotoSans'),
          labelSmall: const TextStyle(fontFamily: 'NotoSans'),
        ),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.deepPurple)
            .copyWith(secondary: Colors.orange),
      ),
      navigatorObservers: [TransitionRouteObserver()],
      initialRoute: LoginScreen.routeName,
      routes: {
        LoginScreen.routeName: (context) =>  Football3DOnboarding(),
        DashboardScreen.routeName: (context) =>  Football3DOnboarding(),
      },
    );
  }
}
