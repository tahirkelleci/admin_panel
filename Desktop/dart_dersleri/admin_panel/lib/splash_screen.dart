import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'admin_panel.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();

    Future.delayed(Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => AdminLoginPage()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          child: Image.asset(
            'assets/load.png',
            width: 150,
            height: 150,
          ),
          builder: (context, child) {
            return Transform.rotate(
              angle: _controller.value * 4 * math.pi,
              child: child,
            );
          },
        ),
      ),
    );
  }
}
