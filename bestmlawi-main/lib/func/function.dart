import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


class CustomFunction {
  static Image base64ToImageMemory(String base64String, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    String cleanBase64 = base64String;
    if (base64String.contains(',')) {
      cleanBase64 = base64String.split(',').last;
    }

    return Image.memory(
      base64Decode(cleanBase64),
      width: width,
      height: height,
      fit: BoxFit.cover,

    );
  }


  static Future<String?> fileToBase64WithErrorHandling(File file) async {
    try {
      if (!await file.exists()) {
        print('File does not exist');
        return null;
      }

      List<int> fileBytes = await file.readAsBytes();
      String base64String = base64Encode(fileBytes);
      return base64String;
    } catch (e) {
      print('Error converting file to base64: $e');
      return null;
    }
  }


  String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
    '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');
    }

  static Future<void> sendEmailWithClient(String name, String phone, String email, String message) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'bestmlawi@gmail.com',
      queryParameters: {
        'subject':  Uri.encodeComponent('$name - $phone - $email'),
        'body': Uri.encodeComponent(message),
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      print('Could not launch email client');
    }
  }
}