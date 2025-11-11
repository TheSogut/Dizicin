import 'package:flutter/material.dart';

Widget buildTag(String text, {double fontSize = 12}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Antonio',
          fontSize: fontSize,
          color: Colors.white,
        ),
      ),
    );
  }