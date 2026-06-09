import 'package:flutter/material.dart';

Widget buildTextField(String label, IconData icon, {bool isPassword = false}) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// العنوان فوق
        Padding(
          padding: const EdgeInsets.only(right: 8.0, top: 8.0),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
              fontFamily: "Tajawal",
            ),
          ),
        ),
    
        const SizedBox(height: 8),
    
        /// الحقل
        TextField(
          obscureText: isPassword,
          decoration: InputDecoration(
            suffixIcon: Icon(icon),
            filled: true,
            fillColor: Colors.grey.shade200,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        
      ],
    ),
  );
}
