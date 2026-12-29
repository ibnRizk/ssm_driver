// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> onLaunch({
  required BuildContext context,
  required String url,
  required String platformName,
}) async {
  final Uri uri = Uri.parse(url);
  if (platformName == 'Whatsapp') {
    //todo remove +20 from url
    if (!await launchUrl(Uri.parse('https://wa.me/+20$url/?text=Hello'))) {
      _showErrorMessage(context, 'Could not launch WhatsApp');
    }
  } else if (platformName == 'Phone Call') {
    await makePhoneCall(phoneNumber: url, context: context);
  } else {
    if (!await launchUrl(uri)) {
      _showErrorMessage(context, 'Could not launch $platformName');
    }
  }
}

void _showErrorMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

//--------------launch phone call
Future<void> makePhoneCall({
  required String phoneNumber,
  required BuildContext context,
}) async {
  final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
  try {
    if (!await launchUrl(phoneUri)) {
      _showErrorMessage(context, 'Could not launch phone call to $phoneNumber');
    }
  } catch (e) {
    _showErrorMessage(context, 'Could not launch phone call to $phoneNumber');
  }
}

//--------------open turn-by-turn directions in Google Maps (app or browser)
Future<void> openMapsDirections({
  required double latitude,
  required double longitude,
  required BuildContext context,
}) => _openMaps(
  Uri.https('www.google.com', '/maps/dir/', <String, String>{
    'api': '1',
    'destination': '$latitude,$longitude',
  }),
  context,
);

//--------------search Google Maps for a place around a point
Future<void> openMapsSearch({
  required String query,
  required double latitude,
  required double longitude,
  required BuildContext context,
}) => _openMaps(
  mapsSearchUri(query: query, latitude: latitude, longitude: longitude),
  context,
);

/// Path segments, not a string path, so a `/` or `?` in [query] is escaped.
@visibleForTesting
Uri mapsSearchUri({
  required String query,
  required double latitude,
  required double longitude,
}) => Uri(
  scheme: 'https',
  host: 'www.google.com',
  pathSegments: <String>[
    'maps',
    'search',
    query,
    '@$latitude,$longitude,15z',
  ],
);

Future<void> _openMaps(Uri uri, BuildContext context) async {
  try {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      _showErrorMessage(context, 'Could not open maps');
    }
  } catch (e) {
    _showErrorMessage(context, 'Could not open maps');
  }
}
