import 'package:flutter/material.dart';

Widget buildAbout({required String text}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 25, right: 25, top: 8),
        child: Text(
          text.isNotEmpty ? text : "Hakkında bilgisi bulunamadı.",
          textAlign: TextAlign.justify,
          style: const TextStyle(fontFamily: 'Antonio'),
        ),
      ),
    ],
  );
}