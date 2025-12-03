import 'package:flutter/material.dart';
import 'package:bestmlawi/func/function.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    String base64Image = "";

    return Center(child: CustomFunction.base64ToImageMemory(base64Image));
  }

}