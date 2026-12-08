import 'package:flutter/material.dart';

class AppSettings {
  static const double screenWidth = 393.0;
  static const double screenHeight = 852.0;
}

class AppColors {
  static const Color royalBlue = Color(0xFF1C4EC4);
  static const Color crimsonRed = Color(0xFFDE2C2C);
  static const Color softLavender = Color(0xFFEAEFFB);
  static const Color softPink = Color(0xFFFCEAEA);
  static const Color darkNavy = Color(0xFF141829);
  static const Color grayBox = Color(0xFFD6D6D6);
  static const Color borderGray = Color(0xFFD1D5DB);
  static const Color textSub = Color(0xFF6B7280);
}

class PostItem {
  final String id;
  final String author;
  final String question;
  final String discovery;
  int likes;
  final int comments;
  bool liked;

  PostItem({
    required this.id,
    required this.author,
    required this.question,
    required this.discovery,
    required this.likes,
    required this.comments,
    required this.liked,
  });
}

class DiagnosisAnswerItem {
  final String title;
  final String reason;
  bool liked;

  DiagnosisAnswerItem({
    required this.title,
    required this.reason,
    required this.liked,
  });
}