import 'dart:async';
import 'package:fe_sektak/session/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'RegisterationScreens/login_screen.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  static const String id = 'Splash_Screen';
  @override
  _SplashScreen createState() => new _SplashScreen();
}

class _SplashScreen extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  SessionManager sessionManager;
  AnimationController _animationController;
  Animation<Color> _colorAnimation;
  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: Duration(seconds: 3));
    _colorAnimation = ColorTween(begin: Colors.green, end: Colors.blue)
        .animate(_animationController);
    sessionManager = SessionManager();
    start();
  }

  Future<void> start() async {
    try {
      await Future.wait([
        sessionManager.getSessionManager(),
        _animationController.forward().orCancel,
      ]);
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    if (sessionManager.isLoggin()) sessionManager.loadSession();
    Navigator.pushReplacementNamed(
        context, sessionManager.isLoggin() ? MainPage.id : LoginScreen.id);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: AnimatedContainer(
          alignment: Alignment.center,
          padding: EdgeInsets.only(right: 40, left: 40),
          duration: Duration(seconds: 3),
          decoration: BoxDecoration(color: Colors.black),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  FadeTransition(
                    opacity: _animationController,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      height: MediaQuery.of(context).size.height / 3,
                      child: Image.asset('assets/images/road.png'),
                    ),
                  ),
                  Text(
                    'Fe Sektak',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, _) => Column(children: [
                          Text(
                            _animationController.isCompleted
                                ? 'Welcome'
                                : '${(_animationController.value * 100).round()}%',
                            style: TextStyle(color: Colors.white),
                          ),
                          LinearProgressIndicator(
                            value: _animationController.value,
                            valueColor: _colorAnimation,
                            backgroundColor: Colors.white,
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )),
    );
  }
}
