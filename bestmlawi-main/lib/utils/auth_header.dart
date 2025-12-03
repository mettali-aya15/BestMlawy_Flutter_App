import 'package:flutter/material.dart';


class AuthHeader extends StatelessWidget {
  final String title;
  final String description;
  const AuthHeader({super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Image.asset("assets/images/TrasparentLogo.png"),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,

                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
