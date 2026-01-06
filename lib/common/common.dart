import 'package:flutter/cupertino.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

nextRoute(
  String page, {
  bool isClearBackRoutes = false,
  dynamic arguments,
}) async {
  if (isClearBackRoutes) {
    return await Navigator.pushNamedAndRemoveUntil(
      navigatorKey.currentContext!,
      page,
      (route) => false,
      arguments: arguments,
    );
  } else {
    return await Navigator.pushNamed(
      navigatorKey.currentContext!,
      page,
      arguments: arguments,
    );
  }
}
