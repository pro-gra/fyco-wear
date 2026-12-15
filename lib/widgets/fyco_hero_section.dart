import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Full-viewport editorial hero for the FYCO Sculpt Jumpsuit storefront.
class FycoHeroSection extends StatefulWidget {
  const FycoHeroSection({super.key});

  @override
  State<FycoHeroSection> createState() => _FycoHeroSectionState();
}

class _FycoHeroSectionState extends State<FycoHeroSection>
    with SingleTickerProviderStateMixin {
  static const _sand = Color(0xFFE5CCB3);
  static const _edge = Color(0xFFC5A384);
  static const _cream = Color(0xFFF6EFE6);
  static const _ink = Color(0xFF1A1A1A);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  void _go(String route) {
    if (mounted) context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 1050;
    final height = size.height;
    final width = size.width;

    return SizedBox(
      width: width,
      height: height,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1 — warm sand radial background.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.16),
                  radius: 1.12,
                  colors: [_sand, _edge],
                  stops: [0, 1],
                ),
              ),
            ),

            // Layer 2 — oversized FYCO wordmark and product sticker.
            Positioned(
              top: compact ? height * .145 : height * .105,
              left: -width * .025,
              right: -width * .025,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'FYCO',
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: compact ? width * .39 : width * .34,
                    height: .78,
                    fontWeight: FontWeight.w900,
                    letterSpacing: compact ? -width * .018 : -width * .012,
                    color: _cream,
                  ),
                ),
              ),
            ),
            Positioned(
              top: compact ? height * .235 : height * .285,
              left: compact ? width * .055 : width * .105,
              child: Transform.rotate(
                angle: -.10,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : 16,
                    vertical: compact ? 7 : 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFEFC),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 14,
                        offset: Offset(2, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    'sculpt-jumpsuit',
                    style: TextStyle(
                      color: _ink,
                      fontSize: compact ? 10 : 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: .4,
                    ),
                  ),
                ),
              ),
            ),

            // Layer 3 — model cutout, grounded by a soft floor shadow.
            Positioned(
              left: 0,
              right: 0,
              bottom: compact ? height * .035 : height * .015,
              height: compact ? height * .69 : height * .79,
              child: AnimatedBuilder(
                animation: _intro,
                builder: (context, child) => Transform.translate(
                  offset: Offset(0, 26 * (1 - Curves.easeOutCubic.transform(_intro.value))),
                  child: Opacity(opacity: _intro.value, child: child),
                ),
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      width: compact ? width * .52 : width * .31,
                      height: compact ? 24 : 34,
                      margin: EdgeInsets.only(bottom: compact ? 5 : 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.elliptical(width * .3, 30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x55000000),
                            blurRadius: compact ? 25 : 38,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        'assets/images/orchid/hero-section.png',
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (context, error, stack) => Image.asset(
                          'assets/images/hero.jpeg',
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                          errorBuilder: (_, __, ___) => _ModelFallback(compact: compact),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Layer 4 — editorial travertine still-life prop on wider screens.
            if (!compact)
              Positioned(
                left: 0,
                bottom: 0,
                width: math.min(width * .29, 390.0).toDouble(),
                height: height * .39,
                child: Image.asset(
                  'assets/images/left_table_prop.png',
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomLeft,
                  errorBuilder: (_, __, ___) => const _TablePropFallback(),
                ),
              ),

            // Layer 5 — hanging product ID card.
            Positioned(
              top: compact ? 50 : 0,
              right: compact ? 14 : 48,
              child: _HangingSculptCard(
                compact: compact,
                onTap: () => _go('/product'),
              ),
            ),

            // Layer 6 — floating pill navigation.
            Positioned(
              top: compact ? 12 : 24,
              left: compact ? 12 : 24,
              right: compact ? 12 : 24,
              child: _FycoNavigation(
                compact: compact,
                onNavigate: _go,
              ),
            ),

            // Layer 7 — collection scroll cue.
            Positioned(
              bottom: compact ? 13 : 20,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'SCROLL INTO THE COLLECTION',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      width: compact ? 118 : 160,
                      height: 8,
                      child: CustomPaint(painter: _DashedScrollPainter()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FycoNavigation extends StatelessWidget {
  const _FycoNavigation({
    required this.compact,
    required this.onNavigate,
  });

  final bool compact;
  final ValueChanged<String> onNavigate;

  static const _cream = Color(0xFFF6EFE6);
  static const _ink = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    if (compact) {
      // Scale the complete pill group as one unit on very narrow phones.
      // This prevents a horizontal RenderFlex overflow without hiding actions.
      return Align(
        alignment: Alignment.topCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _NavPill(
                label: 'FYCO  ☰',
                onTap: () => _showMenu(context),
                compact: true,
              ),
              const SizedBox(width: 18),
              _NavPill(
                label: 'panier',
                onTap: () => onNavigate('/cart'),
                compact: true,
              ),
              const SizedBox(width: 6),
              _NavPill(
                label: 'acheter →',
                onTap: () => onNavigate('/product'),
                compact: true,
                dark: true,
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(right: 184),
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 7,
              children: [
                for (final item in const [
                  'accueil',
                  'collection',
                  'galerie',
                  'combinaison',
                  'faq',
                ])
                  _NavPill(
                    label: item,
                    onTap: () => onNavigate(
                      item == 'accueil' ? '/' : '/product',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 7),
            _NavPill(
              label: '←',
              round: true,
              onTap: () => onNavigate('/'),
            ),
          ],
        ),
        const Spacer(),
        _NavPill(label: 'panier', onTap: () => onNavigate('/cart')),
        const SizedBox(width: 8),
        _NavPill(
          label: 'acheter maintenant →',
          dark: true,
          onTap: () => onNavigate('/product'),
        ),
      ],
    ));
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _cream,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in const [
                ('accueil', '/'),
                ('collection', '/product'),
                ('galerie', '/product'),
                ('combinaison', '/product'),
                ('faq', '/product'),
                ('panier', '/cart'),
              ])
                ListTile(
                  title: Text(
                    item.$1,
                    style: const TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onNavigate(item.$2);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatefulWidget {
  const _NavPill({
    required this.label,
    required this.onTap,
    this.dark = false,
    this.round = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool dark;
  final bool round;
  final bool compact;

  @override
  State<_NavPill> createState() => _NavPillState();
}

class _NavPillState extends State<_NavPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.dark
        ? const Color(0xFF1A1A1A)
        : const Color(0xFFF6EFE6);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.035 : 1,
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          height: widget.round ? 34 : (widget.compact ? 38 : 42),
          constraints: BoxConstraints(
            minWidth: widget.round ? 34 : 0,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: widget.round ? 0 : (widget.compact ? 13 : 17),
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_hovered ? .17 : .09),
                blurRadius: _hovered ? 14 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: widget.onTap,
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: widget.dark
                        ? const Color(0xFFF6EFE6)
                        : const Color(0xFF1A1A1A),
                    fontSize: widget.compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .15,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HangingSculptCard extends StatefulWidget {
  const _HangingSculptCard({
    required this.compact,
    required this.onTap,
  });

  final bool compact;
  final VoidCallback onTap;

  @override
  State<_HangingSculptCard> createState() => _HangingSculptCardState();
}

class _HangingSculptCardState extends State<_HangingSculptCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sway = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final cardWidth = compact ? 112.0 : 164.0;
    final cardHeight = compact ? 178.0 : 246.0;

    return AnimatedBuilder(
      animation: _sway,
      builder: (context, child) => Transform.rotate(
        alignment: Alignment.topCenter,
        angle: math.sin(_sway.value * math.pi) * (compact ? .018 : .025),
        child: child,
      ),
      child: SizedBox(
        width: cardWidth,
        child: Column(
          children: [
            Container(
              width: compact ? 9 : 12,
              height: compact ? 76 : 104,
              decoration: BoxDecoration(
                color: const Color(0xFFECE1D3),
                border: Border(
                  left: BorderSide(color: Colors.white.withOpacity(.65)),
                  right: BorderSide(color: const Color(0xFFB49D87).withOpacity(.65)),
                ),
                gradient: const LinearGradient(
                  colors: [Color(0xFFF8F0E5), Color(0xFFCDBBA8), Color(0xFFF8F0E5)],
                ),
              ),
            ),
            Container(
              width: compact ? 20 : 25,
              height: compact ? 12 : 15,
              decoration: BoxDecoration(
                color: const Color(0xFFC8C8C5),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFF8D8D89)),
                boxShadow: const [
                  BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1)),
                ],
              ),
            ),
            GestureDetector(
              onTap: widget.onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                  child: Container(
                    height: cardHeight,
                    padding: EdgeInsets.all(compact ? 6 : 9),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.27),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0x66FFFFFF)),
                      boxShadow: const [
                        BoxShadow(color: Color(0x26000000), blurRadius: 16, offset: Offset(0, 7)),
                      ],
                    ),
                    child: Container(
                      padding: EdgeInsets.all(compact ? 7 : 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF7F2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: _CardContents(compact: compact),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardContents extends StatelessWidget {
  const _CardContents({required this.compact});
  final bool compact;

  static const _ink = Color(0xFF1A1A1A);
  static const _line = Color(0xFFDCD4CA);

  @override
  Widget build(BuildContext context) {
    final small = compact;
    final titleSize = small ? 6.2 : 8.0;
    final bodySize = small ? 5.5 : 7.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'FYCO SCULPT CARD',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.w900, color: _ink, letterSpacing: .25),
              ),
            ),
            const SizedBox(width: 3),
            Text('2025', style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.w700, color: _ink)),
          ],
        ),
        const SizedBox(height: 5),
        const Divider(height: 1, color: _line),
        SizedBox(height: small ? 5 : 7),
        Text('OFFRE DE LANCEMENT // -20%', style: TextStyle(fontSize: bodySize, fontWeight: FontWeight.w800, color: _ink, letterSpacing: .1)),
        SizedBox(height: small ? 5 : 7),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Image.asset(
                  'assets/images/orchid/hero-section.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFE8DDD0),
                    child: const Icon(Icons.checkroom_outlined, color: Color(0xFF8D7968)),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: small ? 4 : 6),
        _spec('ITEM', 'SCULPT JUMPSUIT', bodySize),
        _spec('COLOR', 'CREAM // OFF-WHITE', bodySize),
        _spec('FEATURES', 'OPEN BACK • 4-WAY STRETCH', bodySize),
        SizedBox(height: small ? 5 : 7),
        SizedBox(
          height: small ? 13 : 18,
          child: CustomPaint(painter: _BarcodePainter()),
        ),
        const SizedBox(height: 3),
        Center(
          child: Text(
            'LIVRAISON OFFERTE AU MAROC',
            maxLines: 1,
            style: TextStyle(fontSize: small ? 4.4 : 5.8, fontWeight: FontWeight.w900, color: _ink, letterSpacing: .15),
          ),
        ),
      ],
    );
  }

  Widget _spec(String label, String value, double size) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 1, color: _line),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: size - .6, color: const Color(0xFF8A8178), fontWeight: FontWeight.w700, letterSpacing: .4)),
            const SizedBox(height: 1),
            Text(value, maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(fontSize: size, color: _ink, fontWeight: FontWeight.w900)),
          ],
        ),
      );
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const widths = [1.0, 2.0, 1.0, 3.0, 1.0, 1.0, 2.0, 1.0, 3.0, 1.0, 2.0, 1.0, 1.0, 3.0, 2.0, 1.0, 2.0, 1.0, 3.0, 1.0, 1.0, 2.0, 1.0, 3.0, 1.0, 2.0];
    final paint = Paint()..color = const Color(0xFF25211D);
    var x = 0.0;
    for (var i = 0; i < widths.length; i++) {
      final barWidth = widths[i] * (size.width / 88);
      if (i.isEven) canvas.drawRect(Rect.fromLTWH(x, 0, barWidth, size.height), paint);
      x += barWidth + size.width / 250;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedScrollPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = const Color(0xAA1A1A1A)
      ..strokeWidth = 1;
    const dash = 4.0;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(math.min(x + dash, size.width).toDouble(), size.height / 2), line);
    }
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 3, Paint()..color = const Color(0xFF1A1A1A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TablePropFallback extends StatelessWidget {
  const _TablePropFallback();

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.bottomLeft,
        child: Container(
          width: 245,
          height: 115,
          decoration: BoxDecoration(
            color: const Color(0xFFD8C8B5),
            borderRadius: const BorderRadius.only(topRight: Radius.circular(18)),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(5, 4))],
          ),
          child: const Padding(
            padding: EdgeInsets.all(15),
            child: Align(
              alignment: Alignment.topLeft,
              child: Text('FYCO  /  LOOKBOOK  Nº 01', style: TextStyle(fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: Color(0xFF6E5948))),
            ),
          ),
        ),
      );
}

class _ModelFallback extends StatelessWidget {
  const _ModelFallback({required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: compact ? 250 : 430,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: compact ? 105 : 145,
              height: compact ? 125 : 175,
              decoration: BoxDecoration(
                color: const Color(0xFF6F5144),
                borderRadius: BorderRadius.circular(70),
              ),
            ),
            Container(
              width: compact ? 190 : 300,
              height: compact ? 300 : 390,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE4D8),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(90)),
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 20)],
              ),
            ),
          ],
        ),
      );
}
