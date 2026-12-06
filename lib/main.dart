import 'package:flutter/material.dart';
import 'package:naseh_digital/app/app.dart';
import 'package:naseh_digital/app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bootstrapResult = await AppBootstrap.run();
  runApp(NasehApp(bootstrapResult: bootstrapResult));
}
