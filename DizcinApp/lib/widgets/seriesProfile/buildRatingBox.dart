

import 'package:flutter/material.dart';

Widget buildRatingBox({
    required Widget icon, // logo (örn: Image.asset veya Icon)
    required String value, // puan (örn: "8.7/10")
    required String subtitle, // açıklama (örn: "1.2M votes")
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // LOGO
          icon,
          const SizedBox(height: 6),

          // DEĞER (ör: 8.7/10)
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'Antonio',
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),

          // ALT YAZI (ör: 1.2M votes)
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white54,
              fontFamily: 'Antonio',
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }