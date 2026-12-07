import 'package:flutter/material.dart';

/// Whether the screens use the iOS look (Cupertino parts and Liquid Glass).
/// The theme's platform decides it, so tests can switch it with a theme.
bool useIosStyle(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.iOS;
