import 'package:flutter/material.dart';

class AppShadows {
  static const card = [
    BoxShadow(
      offset: Offset(0, 6),
      blurRadius: 18,
      color: Color.fromRGBO(2, 6, 23, 0.55),
    ),
  ];

  static const hover = [
    BoxShadow(
      offset: Offset(0, 10),
      blurRadius: 28,
      color: Color.fromRGBO(0, 0, 0, 0.65),
    ),
  ];

  static const board = [
    BoxShadow(
      offset: Offset(0, 12),
      blurRadius: 30,
      color: Color.fromRGBO(0, 0, 0, 0.7),
    ),
  ];
}
