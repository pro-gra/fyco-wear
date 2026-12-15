import 'dart:html' as html;
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FycoAnalyticsColors {
  static const Color background = Color(0xFFF9F6F0);
  static const Color surfaceWarm = Color(0xFFF1EBE1);
  static const Color ink = Color(0xFF141211);
  static const Color inkMuted = Color(0xFF6B6560);
  static const Color line = Color(0xFFE4DCD3);
  static const Color danger = Color(0xFFBA2D25);
}

TextStyle analyticsSans(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color? color,
}) {
  return TextStyle(
    fontFamily: 'Arial',
    fontSize: size,
    fontWeight: weight,
    color: color ?? FycoAnalyticsColors.ink,
  );
}

TextStyle analyticsOverline() => analyticsSans(
  10,
  weight: FontWeight.w800,
  color: FycoAnalyticsColors.inkMuted,
);

/// Anonymous page-view tracking for the public FYCO storefront.
class FycoAnalyticsObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _record(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) _record(newRoute);
  }

  void _record(Route<dynamic> route) {
    var path = route.settings.name;
    if (path == null || !path.startsWith('/')) path = Uri.base.path;
    if (path.startsWith('/admin')) return;
    FycoWebsiteAnalytics.recordPageView(path);
  }
}

class FycoWebsiteAnalytics {
  static String? _visitorId;
  static String? _sessionId;
  static String? _entryPath;

  static String _newId() {
    final random = Random.secure();
    return List.generate(24, (_) => random.nextInt(16).toRadixString(16)).join();
  }

  static String _normalisePath(String path) {
    final clean = path.isEmpty ? '/' : path.split('?').first;
    if (clean.startsWith('/track/')) return '/track/:code';
    if (clean.startsWith('/success/')) return '/success/:code';
    return clean;
  }

  static String _pageTitle(String path) {
    switch (path) {
      case '/': return 'Accueil';
      case '/product': return 'Produit';
      case '/cart': return 'Panier';
      case '/checkout': return 'Paiement';
      case '/auth': return 'Connexion';
      case '/profile': return 'Mon compte';
      case '/track/:code': return 'Suivi de commande';
      case '/success/:code': return 'Confirmation';
      default: return path;
    }
  }

  static Future<void> recordPageView(String rawPath) async {
    final path = _normalisePath(rawPath);
    String visitorId;
    String sessionId;
    String entryPath;
    bool isEntryPage;

    try {
      final local = html.window.localStorage;
      final session = html.window.sessionStorage;
      _visitorId ??= local['fyco_visitor_id'];
      _visitorId ??= _newId();
      local['fyco_visitor_id'] = _visitorId!;
      _sessionId ??= session['fyco_session_id'];
      _sessionId ??= _newId();
      session['fyco_session_id'] = _sessionId!;
      _entryPath ??= session['fyco_entry_path'];
      isEntryPage = _entryPath == null;
      _entryPath ??= path;
      session['fyco_entry_path'] = _entryPath!;
      visitorId = _visitorId!;
      sessionId = _sessionId!;
      entryPath = _entryPath!;
    } catch (_) {
      _visitorId ??= _newId();
      _sessionId ??= _newId();
      _entryPath ??= path;
      visitorId = _visitorId!;
      sessionId = _sessionId!;
      entryPath = _entryPath!;
      isEntryPage = path == entryPath;
    }

    final referrer = html.document.referrer;
    final referrerHost = Uri.tryParse(referrer)?.host ?? '';
    final userAgent = html.window.navigator.userAgent.toLowerCase();
    final device = userAgent.contains('mobile') || userAgent.contains('android') || userAgent.contains('iphone')
        ? 'Mobile'
        : userAgent.contains('ipad') || userAgent.contains('tablet')
            ? 'Tablet'
            : 'Desktop';

    try {
      await FirebaseFirestore.instance.collection('website_analytics').add({
        'event': 'page_view',
        'visitorId': visitorId,
        'sessionId': sessionId,
        'path': path,
        'pageTitle': _pageTitle(path),
        'entryPath': entryPath,
        'isEntryPage': isEntryPage,
        'referrerHost': referrerHost,
        'device': device,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('FYCO analytics event could not be saved: $error');
    }
  }
}

/// Analytics access is restricted to Firebase administrators.
class WebsiteAnalyticsScreen extends StatelessWidget {
  const WebsiteAnalyticsScreen({super.key});

  Widget _accessDenied(BuildContext context, String message) {
    return Scaffold(
      backgroundColor: FycoAnalyticsColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 42),
              const SizedBox(height: 14),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/admin'),
                child: const Text('Retour à l’administration'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return _accessDenied(context, 'Connectez-vous avec un compte administrateur.');
    }

    return FutureBuilder<bool>(
      future: user.getIdTokenResult(true).then(
        (token) => token.claims?['admin'] == true,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data != true) {
          return _accessDenied(context, 'Accès réservé aux administrateurs.');
        }
        return const _WebsiteAnalyticsDashboard();
      },
    );
  }
}

class _WebsiteAnalyticsDashboard extends StatefulWidget {
  const _WebsiteAnalyticsDashboard();

  @override
  State<_WebsiteAnalyticsDashboard> createState() => _WebsiteAnalyticsDashboardState();
}

class _WebsiteAnalyticsDashboardState extends State<_WebsiteAnalyticsDashboard> {
  int _days = 30;

  String _label(String path) {
    const labels = {
      '/': 'Accueil', '/product': 'Produit', '/cart': 'Panier',
      '/checkout': 'Paiement', '/auth': 'Connexion', '/profile': 'Mon compte',
      '/track/:code': 'Suivi de commande', '/success/:code': 'Confirmation',
    };
    return labels[path] ?? path;
  }

  Widget _panel(String title, Widget child, {String? subtitle}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: FycoAnalyticsColors.line),
      boxShadow: const [BoxShadow(color: Color(0x07000000), blurRadius: 16, offset: Offset(0, 5))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: analyticsSans(14, weight: FontWeight.w800)),
      if (subtitle != null) ...[
        const SizedBox(height: 4),
        Text(subtitle, style: analyticsSans(11, color: FycoAnalyticsColors.inkMuted)),
      ],
      const SizedBox(height: 18),
      child,
    ]),
  );

  Widget _metric(String title, String value, String note, IconData icon, Color accent) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: FycoAnalyticsColors.line),
      boxShadow: const [BoxShadow(color: Color(0x07000000), blurRadius: 16, offset: Offset(0, 5))],
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text(title, style: analyticsSans(10, weight: FontWeight.w800, color: FycoAnalyticsColors.inkMuted))),
        Container(width: 36, height: 36, decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: accent, size: 19)),
      ]),
      const SizedBox(height: 14),
      Text(value, style: analyticsSans(29, weight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text(note, style: analyticsSans(10, color: FycoAnalyticsColors.inkMuted)),
    ]),
  );

  Widget _empty(String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 18),
    child: Center(child: Text(value, style: analyticsSans(12, color: FycoAnalyticsColors.inkMuted))),
  );

  Widget _ranked(Map<String, int> values) {
    final rows = values.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    if (rows.isEmpty) return _empty('Aucune donnée pour cette période.');
    final maxValue = rows.first.value;
    return Column(children: rows.take(7).map((row) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(_label(row.key), style: analyticsSans(12, weight: FontWeight.w600))),
          Text('\${row.value}', style: analyticsSans(12, weight: FontWeight.w800)),
        ]),
        const SizedBox(height: 7),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
          value: row.value / maxValue, minHeight: 6,
          backgroundColor: FycoAnalyticsColors.surfaceWarm,
          valueColor: const AlwaysStoppedAnimation(Color(0xFFB58A45)),
        )),
      ]),
    )).toList());
  }

  @override
  Widget build(BuildContext context) {
    final since = DateTime.now().subtract(Duration(days: _days));
    final visits = FirebaseFirestore.instance.collection('website_analytics')
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
      .orderBy('createdAt', descending: true).limit(1000).snapshots();

    return Scaffold(
      backgroundColor: FycoAnalyticsColors.background,
      appBar: AppBar(
        backgroundColor: FycoAnalyticsColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(onPressed: () => context.go('/admin'), icon: const Icon(Icons.arrow_back, size: 19, color: FycoAnalyticsColors.ink)),
        title: Text('FYCO / ANALYTICS', style: analyticsSans(12, weight: FontWeight.w900)),
        actions: [
          TextButton.icon(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout, size: 15),
            label: Text('Déconnexion', style: analyticsSans(11, weight: FontWeight.w700)),
            style: TextButton.styleFrom(foregroundColor: FycoAnalyticsColors.ink),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: visits,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: Color(0xFFB58A45)));
          if (snap.hasError) return Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Impossible de charger les statistiques.\n\${snap.error}', textAlign: TextAlign.center, style: analyticsSans(13, color: FycoAnalyticsColors.danger)),
          ));

          final docs = snap.data?.docs ?? [];
          final visitorIds = <String>{};
          final sessions = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
          final pages = <String, int>{};
          final entries = <String, int>{};
          final sources = <String, int>{};
          final devices = <String, int>{};
          final daily = <DateTime, int>{};

          for (final doc in docs) {
            final data = doc.data();
            final visitor = (data['visitorId'] ?? '').toString();
            final session = (data['sessionId'] ?? '').toString();
            final path = (data['path'] ?? '/').toString();
            if (visitor.isNotEmpty) visitorIds.add(visitor);
            if (session.isNotEmpty) sessions.putIfAbsent(session, () => []).add(doc);
            pages[path] = (pages[path] ?? 0) + 1;
            final timestamp = data['createdAt'] as Timestamp?;
            if (timestamp != null) {
              final date = timestamp.toDate();
              final day = DateTime(date.year, date.month, date.day);
              daily[day] = (daily[day] ?? 0) + 1;
            }
            if (data['isEntryPage'] == true) {
              final entry = (data['entryPath'] ?? path).toString();
              entries[entry] = (entries[entry] ?? 0) + 1;
              final host = (data['referrerHost'] ?? '').toString();
              final source = host.isEmpty ? 'Accès direct' : host;
              sources[source] = (sources[source] ?? 0) + 1;
            }
            final device = (data['device'] ?? 'Inconnu').toString();
            devices[device] = (devices[device] ?? 0) + 1;
          }

          final totalEntries = entries.values.fold<int>(0, (a, b) => a + b);
          final chartValues = List<int>.generate(_days, (i) {
            final date = DateTime.now().subtract(Duration(days: _days - i - 1));
            return daily[DateTime(date.year, date.month, date.day)] ?? 0;
          });
          final maxDaily = chartValues.fold<int>(0, (a, b) => a > b ? a : b);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 36),
            child: Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LayoutBuilder(builder: (context, constraints) => Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('TABLEAU DE BORD', style: analyticsOverline()),
                      const SizedBox(height: 8),
                      Text('Votre boutique, en un coup d’œil.', style: analyticsSans(constraints.maxWidth < 500 ? 21 : 26, weight: FontWeight.w800)),
                      const SizedBox(height: 5),
                      Text('Suivez le trafic et découvrez comment vos clients parcourent FYCO.', style: analyticsSans(12, color: FycoAnalyticsColors.inkMuted)),
                    ])),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: FycoAnalyticsColors.line), borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [for (final days in [7, 30, 90])
                        GestureDetector(
                          onTap: () => setState(() => _days = days),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                            decoration: BoxDecoration(color: _days == days ? FycoAnalyticsColors.ink : Colors.transparent, borderRadius: BorderRadius.circular(7)),
                            child: Text('\${days}j', style: analyticsSans(10, weight: FontWeight.w800, color: _days == days ? Colors.white : FycoAnalyticsColors.inkMuted)),
                          ),
                        ),
                      ]),
                    ),
                  ],
                )),
                const SizedBox(height: 23),
                LayoutBuilder(builder: (context, constraints) {
                  final count = constraints.maxWidth < 540 ? 1 : constraints.maxWidth < 850 ? 2 : 4;
                  final gap = 12.0;
                  final width = (constraints.maxWidth - gap * (count - 1)) / count;
                  final cards = [
                    _metric('VISITEURS UNIQUES', '\${visitorIds.length}', 'Personnes distinctes', Icons.people_alt_outlined, const Color(0xFFB58A45)),
                    _metric('PAGES VUES', '\${docs.length}', 'Consultations enregistrées', Icons.visibility_outlined, const Color(0xFF29231F)),
                    _metric('SESSIONS', '\${sessions.length}', 'Visites sur la boutique', Icons.route_outlined, const Color(0xFF758B78)),
                    _metric('PAGES D’ENTRÉE', '$totalEntries', 'Première page consultée', Icons.login_rounded, const Color(0xFF9A806B)),
                  ];
                  return Wrap(spacing: gap, runSpacing: gap, children: cards.map((card) => SizedBox(width: width, child: card)).toList());
                }),
                const SizedBox(height: 16),
                _panel('Évolution du trafic', SizedBox(
                  height: 190, width: double.infinity,
                  child: maxDaily == 0 ? _empty('Les premières visites apparaîtront ici.') : CustomPaint(
                    painter: _AnalyticsChartPainter(values: chartValues, color: const Color(0xFFB58A45), gridColor: FycoAnalyticsColors.line),
                    child: const SizedBox.expand(),
                  ),
                ), subtitle: 'Pages vues par jour · \$_days derniers jours'),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, constraints) {
                  final left = Column(children: [
                    _panel('Pages les plus consultées', _ranked(pages), subtitle: 'Les contenus qui attirent le plus l’attention'),
                    const SizedBox(height: 16),
                    _panel('Pages de destination', _ranked(entries), subtitle: 'Première page visitée lors d’une session'),
                  ]);
                  final right = Column(children: [
                    _panel('Origine des visiteurs', _ranked(sources), subtitle: 'Sites référents et accès directs'),
                    const SizedBox(height: 16),
                    _panel('Appareils utilisés', devices.isEmpty ? _empty('Les appareils apparaîtront avec les prochaines visites.') : Column(children: (devices.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((entry) {
                      final percent = docs.isEmpty ? 0 : (entry.value / docs.length * 100).round();
                      final icon = entry.key == 'Mobile' ? Icons.smartphone : entry.key == 'Tablet' ? Icons.tablet_mac : Icons.laptop_mac;
                      return Padding(padding: const EdgeInsets.only(bottom: 13), child: Row(children: [
                        Icon(icon, size: 18, color: FycoAnalyticsColors.inkMuted),
                        const SizedBox(width: 10),
                        Expanded(child: Text(entry.key, style: analyticsSans(12, weight: FontWeight.w600))),
                        Text('$percent%', style: analyticsSans(12, weight: FontWeight.w800)),
                        const SizedBox(width: 10),
                        SizedBox(width: 65, child: ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: percent / 100, minHeight: 6, backgroundColor: FycoAnalyticsColors.surfaceWarm, valueColor: const AlwaysStoppedAnimation(Color(0xFF758B78))))),
                      ]));
                    }).toList()), subtitle: 'Répartition des consultations'),
                  ]);
                  if (constraints.maxWidth >= 820) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
                  return Column(children: [left, right]);
                }),
                const SizedBox(height: 16),
                _panel('Parcours récents', sessions.isEmpty ? _empty('Les parcours apparaîtront dès les premières visites.') : Column(
                  children: (sessions.entries.toList()..sort((a, b) {
                    DateTime latest(MapEntry<String, List<QueryDocumentSnapshot<Map<String, dynamic>>> e) {
                      var result = DateTime.fromMillisecondsSinceEpoch(0);
                      for (final doc in e.value) {
                        final date = (doc.data()['createdAt'] as Timestamp?)?.toDate();
                        if (date != null && date.isAfter(result)) result = date;
                      }
                      return result;
                    }
                    return latest(b).compareTo(latest(a));
                  })).take(12).map((entry) {
                    final events = entry.value.toList()..sort((a, b) {
                      final aDate = (a.data()['createdAt'] as Timestamp?)?.toDate();
                      final bDate = (b.data()['createdAt'] as Timestamp?)?.toDate();
                      if (aDate == null || bDate == null) return 0;
                      return aDate.compareTo(bDate);
                    });
                    final first = events.first.data();
                    final last = events.last.data();
                    final date = (first['createdAt'] as Timestamp?)?.toDate();
                    final dateLabel = date == null ? 'Récemment' : MaterialLocalizations.of(context).formatShortDate(date);
                    final paths = events.map((e) => _label((e.data()['path'] ?? '/').toString())).toList();
                    final id = entry.key;
                    return Container(
                      width: double.infinity, margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: FycoAnalyticsColors.background, borderRadius: BorderRadius.circular(11)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.person_outline, size: 18, color: FycoAnalyticsColors.inkMuted),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Visiteur \${id.substring(0, id.length > 8 ? 8 : id.length)}', style: analyticsSans(11, weight: FontWeight.w800))),
                          Text(dateLabel, style: analyticsSans(10, color: FycoAnalyticsColors.inkMuted)),
                          const SizedBox(width: 10),
                          Text('\${events.length} page(s)', style: analyticsSans(10, weight: FontWeight.w800)),
                        ]),
                        const SizedBox(height: 10),
                        Wrap(spacing: 5, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                          for (var i = 0; i < paths.length; i++) ...[
                            if (i > 0) const Icon(Icons.chevron_right, size: 14, color: FycoAnalyticsColors.inkMuted),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(7), border: Border.all(color: FycoAnalyticsColors.line)), child: Text(paths[i], style: analyticsSans(10, weight: FontWeight.w600))),
                          ],
                        ]),
                        const SizedBox(height: 8),
                        Text('Entrée : \${_label((first['entryPath'] ?? first['path'] ?? '/').toString())}  ·  Appareil : \${last['device'] ?? 'Inconnu'}', style: analyticsSans(10, color: FycoAnalyticsColors.inkMuted)),
                      ]),
                    );
                  }).toList(),
                ), subtitle: 'Navigation observée pour les dernières sessions'),
                const SizedBox(height: 20),
                Center(child: Text('FYCO · ANALYTICS · DONNÉES ANONYMISÉES', style: analyticsSans(9, weight: FontWeight.w800, color: FycoAnalyticsColors.inkMuted))),
              ]),
            )),
          );
        },
      ),
    );
  }
}

class _AnalyticsChartPainter extends CustomPainter {
  const _AnalyticsChartPainter({required this.values, required this.color, required this.gridColor});
  final List<int> values;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const left = 8.0, right = 8.0, top = 12.0, bottom = 22.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final maxValue = values.fold<int>(1, (a, b) => a > b ? a : b).toDouble();
    final grid = Paint()..color = gridColor..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = top + height * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
    }
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1 ? left + width / 2 : left + width * i / (values.length - 1);
      final y = top + height - values[i] / maxValue * height;
      points.add(Offset(x, y));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final p = points[i - 1], q = points[i], mid = (p.dx + q.dx) / 2;
      path.cubicTo(mid, p.dy, mid, q.dy, q.dx, q.dy);
    }
    final fill = Path.from(path)..lineTo(points.last.dx, top + height)..lineTo(points.first.dx, top + height)..close();
    canvas.drawPath(fill, Paint()..shader = LinearGradient(colors: [color.withValues(alpha: .2), color.withValues(alpha: .01)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(left, top, width, height)));
    canvas.drawPath(path, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round);
    final dots = Paint()..color = color;
    for (final point in points) {
      canvas.drawCircle(point, values.length > 45 ? 1.6 : 2.5, dots);
    }
    final labels = ['Début', 'Milieu', 'Récent'];
    for (var i = 0; i < labels.length; i++) {
      final painter = TextPainter(text: TextSpan(text: labels[i], style: TextStyle(fontFamily: 'Arial', fontSize: 9, color: FycoAnalyticsColors.inkMuted)), textDirection: TextDirection.ltr)..layout();
      final x = left + width * i / 2 - painter.width / 2;
      painter.paint(canvas, Offset(x.clamp(0, size.width - painter.width), size.height - 14));
    }
  }

  @override
  bool shouldRepaint(covariant _AnalyticsChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color || oldDelegate.gridColor != gridColor;
}
