import 'package:flutter/material.dart';

Widget buildRichText() {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: const Expanded(
      child: Text.rich(
        TextSpan(
          text: "أوافق على",
          style: TextStyle(
              fontSize: 14, color: Colors.black54, fontFamily: 'Tajawal'),
          children: [
            TextSpan(
              text: "الشروط والأحكام",
              style: TextStyle(
                fontSize: 12,
                color: Color(0xff119698),
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
            TextSpan(
              text: "و",
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
            TextSpan(
              text: "سياسة الخصوصية",
              style: TextStyle(
                fontSize: 14,
                color: Color(0xff119698),
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
