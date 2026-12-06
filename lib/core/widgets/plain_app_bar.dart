import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Empty white app bar (status bar styling only).
AppBar buildPlainAppBar() {
  return AppBar(
    backgroundColor: Colors.white,
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarBrightness: Brightness.dark,
    ),
    automaticallyImplyLeading: false,
  );
}
