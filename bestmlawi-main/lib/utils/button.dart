import 'package:bestmlawi/global_var.dart';
import 'package:flutter/material.dart';

class Button extends StatelessWidget {
  final String label;
  final String status;
  final bool hasIcon;
  final IconData icon;
  VoidCallback? onPressed;

  Button({super.key, required this.label, required this.onPressed,  this.status = 'Primery', this.hasIcon = false,this.icon = Icons.abc });


  @override
  Widget build(BuildContext context) {
    if (status == 'Primery'){
      return ElevatedButton.icon(

        onPressed: onPressed,
        label: Text(
          label,
          style: TextStyle(
              color: textInverseColor
          ),
        ),
        icon: hasIcon ? Icon(icon) : null,
        style: ElevatedButton.styleFrom(

          backgroundColor: brandColor,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          minimumSize: Size(double.infinity, 50),
        )
      );
    }
    else {
      return OutlinedButton.icon(
        icon: hasIcon ? Icon(icon) : null,
        label: Text(
          label,
        ),
        onPressed: onPressed,
          style:OutlinedButton.styleFrom(
            backgroundColor: bgPrimaryColor,
            foregroundColor: textPrimeryColor,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            minimumSize: Size(double.infinity, 50),
            side: BorderSide(color: borderColor),
          ),
      );
    }

  }
}
