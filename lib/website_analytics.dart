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

class _WebsiteAnalyticsDashboard extends StatelessWidget {
  const _WebsiteAnalyticsDashboard();

  String _label(String path) {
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

  Widget _metric(String title, String value, IconData icon) {
    return SizedBox(
      width: 225,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: FycoAnalyticsColors.line)),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: FycoAnalyticsColors.surfaceWarm, borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: FycoAnalyticsColors.ink, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: analyticsSans(10, weight: FontWeight.w700, color: FycoAnalyticsColors.inkMuted)),
            const SizedBox(height: 4),
            Text(value, style: analyticsSans(23, weight: FontWeight.w800)),
          ])),
        ]),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: FycoAnalyticsColors.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: analyticsSans(14, weight: FontWeight.w800)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }

  Widget _rankedRows(List<MapEntry<String, int>> entries) {
    if (entries.isEmpty) return Text('Aucune donn茅e pour le moment.', style: analyticsSans(12, color: FycoAnalyticsColors.inkMuted));
    return Column(children: entries.take(8).map((e) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(child: Text(_label(e.key), style: analyticsSans(12, weight: FontWeight.w600))),
        Text('${e.value}', style: analyticsSans(12, weight: FontWeight.w800)),
      ]),
    )).toList());
  }

  @override
  Widget build(BuildContext context) {
    final since = DateTime.now().subtract(const Duration(days: 30));
    final visits = FirebaseFirestore.instance
        .collection('website_analytics')
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .orderBy('createdAt', descending: true)
        .limit(1000)
        .snapshots();

    return Scaffold(
      backgroundColor: FycoAnalyticsColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(onPressed: () => context.go('/admin'), icon: const Icon(Icons.arrow_back_ios_new, size: 17, color: FycoAnalyticsColors.ink)),
        title: Text('Website Analytics', style: analyticsSans(16, weight: FontWeight.w800)),
        actions: [
          TextButton(onPressed: () => FirebaseAuth.instance.signOut(), child: Text('D茅connexion', style: analyticsSans(13, color: FycoAnalyticsColors.ink))),

          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: visits,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snap.hasError) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Impossible de charger les statistiques. V茅rifiez les r猫gles Firestore.\n${snap.error}', style: analyticsSans(13, color: FycoAnalyticsColors.danger)),
            ));
          }

          final docs = snap.data?.docs ?? [];
          final visitorIds = <String>{};
          final sessionEvents = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
          final pageCounts = <String, int>{};
          final entryCounts = <String, int>{};
          final deviceCounts = <String, int>{};
          final sourceCounts = <String, int>{};

          for (final doc in docs) {
            final data = doc.data();
            final visitor = (data['visitorId'] ?? '').toString();
            final session = (data['sessionId'] ?? '').toString();
            final path = (data['path'] ?? '/').toString();
            if (visitor.isNotEmpty) visitorIds.add(visitor);
            if (session.isNotEmpty) sessionEvents.putIfAbsent(session, () => []).add(doc);
            pageCounts[path] = (pageCounts[path] ?? 0) + 1;
            if (data['isEntryPage'] == true) {
              final entry = (data['entryPath'] ?? path).toString();
              entryCounts[entry] = (entryCounts[entry] ?? 0) + 1;
            }
            final device = (data['device'] ?? 'Unknown').toString();
            deviceCounts[device] = (deviceCounts[device] ?? 0) + 1;
            if (data['isEntryPage'] == true) {
              final referrer = (data['referrerHost'] ?? '').toString();
              final source = referrer.isEmpty ? 'Direct / Aucun r茅f茅rent' : referrer;
              sourceCounts[source] = (sourceCounts[source] ?? 0) + 1;
            }
          }

          final topPages = pageCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final topEntries = entryCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final topSources = sourceCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final sessions = sessionEvents.entries.toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('COMPORTEMENT DES VISITEURS', style: analyticsOverline()),
                  const SizedBox(height: 6),
                  Text('Comprenez comment les visiteurs d茅couvrent FYCO et naviguent sur le site.', style: analyticsSans(13, color: FycoAnalyticsColors.inkMuted)),
                  const SizedBox(height: 8),
                  Text('30 derniers jours 路 Jusqu鈥櫭?1 000 pages vues r茅centes', style: analyticsSans(11, color: FycoAnalyticsColors.inkMuted)),
                  const SizedBox(height: 18),
                  Wrap(spacing: 12, runSpacing: 12, children: [
                    _metric('VISITEURS UNIQUES', '${visitorIds.length}', Icons.people_outline),
                    _metric('PAGES VUES', '${docs.length}', Icons.visibility_outlined),
                    _metric('SESSIONS', '${sessionEvents.length}', Icons.route_outlined),
                    _metric('PAGES D鈥橢NTR脡E', '${entryCounts.values.fold<int>(0, (a, b) => a + b)}', Icons.login_outlined),
                  ]),
                  const SizedBox(height: 18),
                  LayoutBuilder(builder: (context, constraints) {
                    if (constraints.maxWidth >= 980) {
                      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: _sectionCard(title: 'Pages les plus consult茅es', child: _rankedRows(topPages))),
                        const SizedBox(width: 12),
                        Expanded(child: _sectionCard(title: 'Pages d鈥檈ntr茅e', child: _rankedRows(topEntries))),
                        const SizedBox(width: 12),
                        Expanded(child: _sectionCard(title: 'Sources de trafic', child: _rankedRows(topSources))),
                      ]);
                    }
                    return Column(children: [
                      _sectionCard(title: 'Pages les plus consult茅es', child: _rankedRows(topPages)),
                      const SizedBox(height: 14),
                      _sectionCard(title: 'Pages d鈥檈ntr茅e', child: _rankedRows(topEntries)),
                      const SizedBox(height: 14),
                      _sectionCard(title: 'Sources de trafic', child: _rankedRows(topSources)),
                    ]);
                  }),
                  const SizedBox(height: 14),
                  _sectionCard(
                    title: 'Parcours r茅cents des visiteurs',
                    child: sessions.isEmpty
                        ? Text('Les parcours appara卯tront d猫s les premi猫res visites.', style: analyticsSans(12, color: FycoAnalyticsColors.inkMuted))
                        : Column(children: sessions.take(15).map((entry) {
                            final events = entry.value..sort((a, b) {
                              final at = a.data()['createdAt'] as Timestamp?;
                              final bt = b.data()['createdAt'] as Timestamp?;
                              if (at == null || bt == null) return 0;
                              return at.compareTo(bt);
                            });
                            final first = events.first.data();
                            final last = events.last.data();
                            final firstTime = (first['createdAt'] as Timestamp?)?.toDate();
                            final timeLabel = firstTime == null ? 'R茅cemment' : MaterialLocalizations.of(context).formatShortDate(firstTime);
                            final pathLabels = events.map((e) => _label((e.data()['path'] ?? '/').toString())).toList();
                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: FycoAnalyticsColors.background, borderRadius: BorderRadius.circular(6)),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Expanded(child: Text('Visiteur ${entry.key.substring(0, entry.key.length > 8 ? 8 : entry.key.length)} 路 $timeLabel', style: analyticsSans(11, weight: FontWeight.w800))),
                                  Text('${events.length} pages', style: analyticsSans(10, weight: FontWeight.w700, color: FycoAnalyticsColors.inkMuted)),
                                ]),
                                const SizedBox(height: 8),
                                Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                                  for (var i = 0; i < pathLabels.length; i++) ...[
                                    if (i > 0) Icon(Icons.chevron_right, size: 14, color: FycoAnalyticsColors.inkMuted),
                                    Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: FycoAnalyticsColors.line)), child: Text(pathLabels[i], style: analyticsSans(10, weight: FontWeight.w600))),
                                  ],
                                ]),
                                const SizedBox(height: 4),
                                Text('Entr茅e : ${_label((first['entryPath'] ?? first['path'] ?? '/').toString())} 路 Appareil : ${last['device'] ?? 'Inconnu'}', style: analyticsSans(10, color: FycoAnalyticsColors.inkMuted)),
                              ]),
                            );
                          }).toList()),
                  ),
                  const SizedBox(height: 14),
                  _sectionCard(
                    title: 'Appareils',
                    child: Row(children: deviceCounts.entries.map((e) => Expanded(child: Column(children: [
                      Text('${e.value}', style: analyticsSans(20, weight: FontWeight.w800)),
                      Text(e.key, style: analyticsSans(11, color: FycoAnalyticsColors.inkMuted)),
                    ]))).toList()),
                  ),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
