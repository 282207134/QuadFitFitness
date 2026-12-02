import 'package:flutter/material.dart';

enum QuadPage {
  splash,
  introOne,
  introTwo,
  introThree,
  login,
  account,
  personal,
  goal,
  otp,
  forgot,
  email,
  password,
  home,
  workout,
  schedule,
  training,
  start,
  profile,
  birth,
  gender,
  weight,
  height,
  membership,
  error,
  success,
  settings,
  discover,
  notifications,
  notice,
  play;

  String get route => '/$name';
}

extension QuadNavigation on BuildContext {
  Future<T?> open<T>(QuadPage page, [Object? data]) =>
      Navigator.of(this).pushNamed<T>(page.route, arguments: data);

  void replace(QuadPage page, [Object? data]) =>
      Navigator.of(this).pushReplacementNamed(page.route, arguments: data);

  void reset(QuadPage page) =>
      Navigator.of(this).pushNamedAndRemoveUntil(page.route, (_) => false);

  void backOr(QuadPage page) {
    final navigator = Navigator.of(this);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      replace(page);
    }
  }
}
