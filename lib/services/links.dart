import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';

Future<void> openExternal(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('開けませんでした')));
  }
}

Future<void> callShop(BuildContext context) async {
  final tel = AppConfig.phoneNumber.replaceAll('-', '');
  final ok = await launchUrl(Uri.parse('tel:$tel'));
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('電話をかけられません（${AppConfig.phoneNumber}）')));
  }
}
