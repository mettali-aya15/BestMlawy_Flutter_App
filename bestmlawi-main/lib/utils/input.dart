import 'package:bestmlawi/global_var.dart';
import 'package:flutter/material.dart';

class Input extends StatelessWidget {
  final String label;
  final bool hasIcon;
  final IconData icon;
  final TextEditingController controller;
  const Input({super.key, required this.controller, required this.label, this.hasIcon = false, this.icon = Icons.abc});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.text,
        style: TextStyle(
          color: textSecondaryColor,

        ),
        decoration: InputDecoration(
          constraints: BoxConstraints(maxHeight: 50),
          hintText: label,
          hintStyle: TextStyle(
            color: textSecondaryColor,
          ),
          filled: true,
          fillColor: bgSecondryColor,
          prefixIcon: hasIcon ? Icon(icon, color: textSecondaryColor) : null,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: borderColor,
              width: 1.0,
            ),
            borderRadius: BorderRadius.circular(12.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: textSecondaryColor,
              width: 1.0,
            ),
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),

      ),
    );
  }
}
