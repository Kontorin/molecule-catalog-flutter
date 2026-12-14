import 'package:web/web.dart' as web;

bool get isNetworkOffline => !web.window.navigator.onLine;
