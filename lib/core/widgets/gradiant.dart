import 'package:flutter/material.dart';
import 'package:naseh_digital/core/theme/app_colors.dart';

class Gradiant extends StatelessWidget {
  const Gradiant({super.key});

  @override
  Widget build(BuildContext context) {
    return  Container(
                  height: MediaQuery.sizeOf(context).height * 0.35,
                  decoration: BoxDecoration(
                gradient: LinearGradient(
                      colors: [
                        primaryColor.withAlpha(90),
                        primaryColor.withAlpha(40),
                        primaryColor.withAlpha(30),
                         primaryColor.withAlpha(20),
                           primaryColor.withAlpha(2),
                          Colors.white.withAlpha(5),
                      ], // start and end colors
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                );
  }
}