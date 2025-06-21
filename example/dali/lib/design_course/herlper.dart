import 'package:flutter/material.dart';
import 'package:dali/design_course/course_info_screen.dart';
import 'package:dali/design_course/popular_course_list_view.dart';

class AppNavigator {
  static void goToMatchDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FootballMatchListView()),
    );
  }

  static void goToMatchList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FootballMatchListView()),
    );
  }

  static void goToStats(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FootballMatchListView()), // Replace with your actual stats screen
    );
  }

  // Add other navigation methods as needed
}