import 'package:flutter/material.dart';
const lightcolor=Color.fromARGB(255, 0, 119, 225);
const darkcolor=Color.fromARGB(255, 0, 75, 136);

const cardStyle = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.all(Radius.circular(15)),
  boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
);

const headerTextStyle = TextStyle(
  fontSize: 28,
  fontWeight: FontWeight.bold,
  color: Color(0xFF02103F),
);

final ButtonStyle backButtonStyle = ElevatedButton.styleFrom(
  foregroundColor: Colors.white,
  backgroundColor: Colors.transparent,
  shadowColor: Colors.transparent,
  side: const BorderSide(color: Colors.white70),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
);

final ButtonStyle saveButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF007BFF),
  foregroundColor: Colors.white,
  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
);

final ButtonStyle continueButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: const Color(0xFF28A745),
  foregroundColor: Colors.white,
  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
);
