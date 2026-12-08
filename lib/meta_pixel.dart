import 'dart:html' as html;
import 'dart:js_util' as js_util;
import 'package:flutter/widgets.dart';

/// Browser-side Meta Pixel bridge for this Flutter Web storefront.
class MetaPixel {
  static void track(
    String eventName, {
    Map<String, dynamic>? parameters,
    String? eventId,
  }) {
    try {
      final tracker = js_util.getProperty<Object?>(html.window, 'fycoMetaTrack');
      if (tracker == null) return;
      js_util.callMethod<Object?>(
        html.window,
        'fycoMetaTrack',
        [
          eventName,
          parameters == null ? null : js_util.jsify(parameters),
          eventId,
        ],
      );
    } catch (_) {
      // Tracking must never interrupt checkout or order creation.
    }
  }

  static Map<String, String?> get browserContext {
    final cookies = html.document.cookie ?? '';
    String? readCookie(String name) {
      final match = RegExp('(?:^|;\\s*)${RegExp.escape(name)}=([^;]+)')
          .firstMatch(cookies);
      return match?.group(1);
    }

    return {'fbp': readCookie('_fbp'), 'fbc': readCookie('_fbc')};
  }

  static String get userAgent => html.window.navigator.userAgent;
  static String get currentUrl => html.window.location.href;
}

/// Tracks Flutter route changes because the storefront is a single-page app.
class MetaPixelNavigatorObserver extends NavigatorObserver {
  bool _skipFirstPush = true;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (_skipFirstPush) {
      _skipFirstPush = false;
      return; // The base snippet already tracks the initial PageView.
    }
    MetaPixel.track('PageView');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    MetaPixel.track('PageView');
  }
}
