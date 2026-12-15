import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontVariation;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

/// Editorial orchid storefront for FYCO. Commerce routes remain owned by the
/// existing GoRouter configuration; this screen only replaces the home UI.
class FycoOrchidHomeScreen extends StatefulWidget {
  const FycoOrchidHomeScreen({super.key});

  @override
  State<FycoOrchidHomeScreen> createState() => _FycoOrchidHomeScreenState();
}

class _FycoOrchidHomeScreenState extends State<FycoOrchidHomeScreen>
    with TickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  late final AnimationController _intro;
  late final AnimationController _marquee;
  Timer? _lookTimer;
  int _look = 0;
  bool _collageVisible = false;
  bool _marqueeVisible = false;
  double _scrollOffset = 0;

  static const _bezel = Color(0xFFEFE6F1);
  static const _panel = Color(0xFFF4EEF6);
  static const _panel2 = Color(0xFFF3E9F4);
  static const _ink = Color(0xFF26132A);
  static const _muted = Color(0xFF6E5873);
  static const _pill = Color(0xFF2D1833);
  static const _line = Color(0xFFC9B6CF);
  static const _fallback = Color(0xFFCDB4D6);

  static const _heroAsset = 'assets/images/orchid/hero-athlete.png';
  static const _collageAsset = 'assets/images/orchid/collage-sheet.webp';
  static const _marqueeAsset = 'assets/images/orchid/marquee-sheet.webp';

  TextStyle _archivo(double size,
          {FontWeight weight = FontWeight.w400,
          Color color = _ink,
          double spacing = 0,
          double height = 1.0,
          double stretch = 1}) =>
      GoogleFonts.archivo(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        height: height,
        fontVariations: [FontVariation('wdth', 100 * stretch)],
      );

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
    _marquee = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    _marquee.addListener(() {
      if (mounted && _marqueeVisible) setState(() {});
    });
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final next = _scroll.offset;
    if ((next - _scrollOffset).abs() > .5) {
      setState(() => _scrollOffset = next);
    }
    final size = MediaQuery.sizeOf(context);
    final collageTop = size.height * .956 - next;
    final marqueeTop = size.height * 1.912 - next;
    if (!_collageVisible && (collageTop < size.height * .82)) {
      setState(() => _collageVisible = true);
    }
    if (!_marqueeVisible && (marqueeTop < size.height * .85)) {
      setState(() => _marqueeVisible = true);
      _startLooks();
    }
  }

  void _startLooks() {
    _lookTimer ??= Timer.periodic(const Duration(milliseconds: 1270), (_) {
      if (mounted) setState(() => _look = (_look + 1) % 4);
    });
  }

  @override
  void dispose() {
    _lookTimer?.cancel();
    _intro.dispose();
    _marquee.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _shop() => context.push('/product');

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final phone = media.width < 821;
    final u = phone
        ? media.width / 390
        : math.min(media.width / 1440.0, media.height / 956).toDouble();
    return Scaffold(
      backgroundColor: _bezel,
      body: SingleChildScrollView(
        controller: _scroll,
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            _hero(phone, u, media),
            _collage(phone, u, media),
            _freshFits(phone, u, media),
          ],
        ),
      ),
    );
  }

  Widget _panel({required Widget child, required bool phone, required double u,
      required Color color, required double height}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: (phone ? 8.0 : 16.0) * u),
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular((phone ? 24.0 : 36.0) * u),
      ),
      child: child,
    );
  }

  Widget _hero(bool phone, double u, Size media) {
    final double panelHeight = (phone ? math.max(820.0.0 * u, media.height) : 924.0.0 * u).toDouble();
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOutCubic);
    return SizedBox(
      height: panelHeight + (phone ? 0.0 : 32.0.0.0 * u),
      child: Padding(
        padding: EdgeInsets.only(top: (phone ? 0.0 : 16.0) * u),
        child: _panel(
          phone: phone,
          u: u,
          color: const Color(0xFFEBDDEF),
          height: panelHeight,
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            return Stack(clipBehavior: Clip.hardEdge, children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFE4D0EA), Color(0xFFEBDDEF), Color(0xFFF8F1F9)],
                      stops: [0, .45, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: -1.0.0 * u,
                left: (w - (phone ? 200.0 : 560.0) * u) / 2,
                width: (phone ? 200.0 : 560.0) * u,
                height: (phone ? 34.0 : 61.0) * u,
                child: CustomPaint(painter: _NotchPainter(_bezel)),
              ),
              Positioned(
                top: (phone ? 6.0 : 10.0) * u,
                left: 0,
                right: 0,
                child: Center(
                  child: Text('FYCO', style: _archivo(phone ? 19.0.0 * u : 33.0.0 * u,
                      weight: FontWeight.w400, spacing: (phone ? 3.8 : 6.6) * u)),
                ),
              ),
              if (!phone)
                Positioned(
                  left: 40.0 * media.width / 1440.0,
                  top: 33.0.0 * u,
                  child: FadeTransition(opacity: fade, child: _navLinks(u, false)),
                )
              else
                Positioned(
                  left: 16.0.0 * u,
                  top: 20.0.0 * u,
                  child: FadeTransition(opacity: fade, child: _navLinks(u, true)),
                ),
              if (!phone)
                Positioned(
                  right: 41.0 * media.width / 1440.0,
                  top: 17.0.0 * u,
                  child: FadeTransition(
                    opacity: fade,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _navText('SEASONAL', u),
                      SizedBox(width: 31.0.0 * u),
                      _navText('ACCESSORIES', u),
                      SizedBox(width: 20.0.0 * u),
                      _darkPill('SIGN  IN / UP', u, onTap: () => context.push('/auth')),
                      SizedBox(width: 10.0.0 * u),
                      _lockButton(44.0.0 * u, 15.0.0 * u, () => context.push('/auth')),
                    ]),
                  ),
                )
              else
                Positioned(
                  right: 10.0.0 * u,
                  top: 8.0.0 * u,
                  child: FadeTransition(opacity: fade,
                      child: _lockButton(34.0.0 * u, 13.0.0 * u, () => context.push('/auth'))),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: FadeTransition(opacity: fade, child: CustomPaint(painter: _RaysPainter())),
                ),
              ),
              Positioned(
                top: (phone ? 111.0 : 92.0) * u,
                left: (w - (phone ? 620.0 : 1161.0) * u) / 2,
                width: (phone ? 620.0 : 1161.0) * u,
                height: panelHeight,
                child: FadeTransition(
                  opacity: fade,
                  child: AnimatedBuilder(
                    animation: _intro,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, (phone ? -150.0 : -236.0) * u * (1 - _intro.value)),
                      child: child,
                    ),
                    child: _safeImage(_heroAsset, fit: BoxFit.contain,
                        fallback: _AthletePlaceholder(scale: u)),
                  ),
                ),
              ),
              Positioned(
                top: (phone ? 70.0 : 120.0) * u,
                left: 0,
                right: 0,
                child: FadeTransition(opacity: fade, child: _heroHeadline(phone, u)),
              ),
              Positioned(
                top: (phone ? 148.0 : 270.0) * u,
                left: 0,
                right: 0,
                child: FadeTransition(opacity: fade, child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _darkPill('SHOP NOW', u, onTap: _shop,
                        height: (phone ? 38.0 : 44.0) * u, fontSize: (phone ? 11.5 : 13.5) * u),
                    SizedBox(width: 8.0.0 * u),
                    _lightPill('EXPLORE ALL', u, onTap: _shop,
                        height: (phone ? 38.0 : 44.0) * u, fontSize: (phone ? 11.5 : 13.5) * u),
                  ],
                )),
              ),
              if (!phone) ...[
                Positioned(left: 40.0 * media.width / 1440.0, top: 578.0.0 * u,
                    child: FadeTransition(opacity: fade, child: _avatars(u))),
                Positioned(left: 40.0 * media.width / 1440.0, top: 668.0.0 * u, width: 262.0.0 * u,
                    child: FadeTransition(opacity: fade, child: Text(
                      'Soft knit layers that move with every single rep. Our orchid winter drop keeps you warm on dark runs and late gym sessions.',
                      style: _archivo(14.2.0.0 * u, color: _muted, height: 1.52, spacing: -.14.0.0 * u),
                    ))),
                Positioned(right: 42.0 * media.width / 1440.0, top: 617.0.0 * u,
                    width: 280.0.0 * u, height: 187.0.0 * u,
                    child: FadeTransition(opacity: fade, child: _videoCard(u))),
              ] else ...[
                Positioned(left: 14.0.0 * u, bottom: 150.0.0 * u,
                    child: FadeTransition(opacity: fade, child: _avatars(u, size: 34.0.0 * u, overlap: 10.0.0 * u))),
                Positioned(right: 12.0.0 * u, bottom: 16.0.0 * u, width: 128.0.0 * u, height: 86.0.0 * u,
                    child: FadeTransition(opacity: fade, child: _videoCard(u, compact: true))),
              ],
            ]);
          }),
        ),
      ),
    );
  }

  Widget _navLinks(double u, bool phone) {
    final labels = phone ? ['SHOP', 'MEN'] : ['SHOP', 'MEN', 'WOMEN', 'TRENDING'];
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (int i = 0; i < labels.length; i++) ...[
        if (i > 0) SizedBox(width: (phone ? 14.0 : 30.0) * u),
        GestureDetector(onTap: _shop, child: _navText(labels[i], u, small: phone)),
      ],
    ]);
  }

  Widget _navText(String label, double u, {bool small = false}) => Text(
    label,
    style: _archivo((small ? 11.0 : 13.0.5) * u, weight: FontWeight.w500, spacing: -.12.0.0 * u),
  );

  Widget _darkPill(String label, double u, {VoidCallback? onTap, double? height, double? fontSize}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: height ?? 44.0.0 * u,
          padding: EdgeInsets.symmetric(horizontal: 22.0.0 * u),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: _pill, borderRadius: BorderRadius.circular(99)),
          child: Text(label, style: _archivo(fontSize ?? 13.5.0.0 * u,
              weight: FontWeight.w500, color: Colors.white)),
        ),
      );

  Widget _lightPill(String label, double u, {VoidCallback? onTap, double? height, double? fontSize}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: height ?? 44.0.0 * u,
          padding: EdgeInsets.symmetric(horizontal: 21.0.0 * u),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
          child: Text(label, style: _archivo(fontSize ?? 13.5.0.0 * u, weight: FontWeight.w500)),
        ),
      );

  Widget _lockButton(double size, double iconSize, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _pill,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE4D0EA), width: 2),
          ),
          child: Icon(Icons.lock_outline_rounded, color: Colors.white, size: iconSize),
        ),
      );

  Widget _heroHeadline(bool phone, double u) => Column(children: [
    _headlineLine('GEAR UP EVERY SEASON', phone ? 28.5.0.0 * u : 64.5.0.0 * u, u,
        weight: FontWeight.w800),
    _headlineLine('EVERY WORKOUT!', phone ? 28.5.0.0 * u : 64.5.0.0 * u, u,
        weight: FontWeight.w800, stencil: true),
  ]);

  Widget _headlineLine(String text, double size, double u,
      {FontWeight weight = FontWeight.w700, bool stencil = false}) =>
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(TextSpan(children: [
          for (final c in text.split(''))
            TextSpan(text: c, style: _archivo(size,
                weight: stencil && c != '!' ? FontWeight.w400 : weight,
                spacing: stencil ? -.01 * size : -.035 * size)),
        ]), maxLines: 1),
      );

  Widget _avatars(double u, {double? size, double? overlap}) {
    final s = size ?? 45.0.0 * u;
    final o = overlap ?? 13.0.0 * u;
    return Row(children: [
      for (int i = 0; i < 3; i++)
        Transform.translate(
          offset: Offset(-i * o, 0),
          child: Container(
            width: s, height: s,
            margin: EdgeInsets.only(right: i == 2 ? 0 : -o),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEADDEE), width: 2.0.0 * u),
              color: _fallback,
            ),
            child: ClipOval(child: _sheetCrop(
              _collageAsset, 2048, 2048,
              [const Rect.fromLTWH(1452,1186,130,130), const Rect.fromLTWH(1200,1146,135,135), const Rect.fromLTWH(1690,1150,135,135)][i],
              const Offset(.5,.5), fallback: _fallback)),
          ),
        ),
    ]);
  }

  Widget _videoCard(double u, {bool compact = false}) => ClipRRect(
    borderRadius: BorderRadius.circular((compact ? 12.0 : 16.0) * u),
    child: Stack(fit: StackFit.expand, children: [
      _sheetCrop(_collageAsset, 2048, 2048,
          const Rect.fromLTWH(1036,1036,982,983), const Offset(.5,.62), fallback: _fallback),
      Center(child: Container(
        width: (compact ? 32.0 : 48.0) * u, height: (compact ? 32.0 : 48.0) * u,
        decoration: BoxDecoration(color: _pill.withOpacity(.78), shape: BoxShape.circle),
        child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: (compact ? 20.0 : 30.0) * u),
      )),
    ]),
  );

  Widget _collage(bool phone, double u, Size media) {
    final double height = ((phone ? 760.0 : 956.0) * u).toDouble();
    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsets.only(top: 16.0.0 * u),
        child: _panel(phone: phone, u: u, color: _panel, height: height - 32.0.0 * u,
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            return Stack(clipBehavior: Clip.hardEdge, children: [
              if (phone) ...[
                Positioned(left:130.0*u,top:190.0*u,width:230.0*u,height:324.0*u,
                  child:DecoratedBox(decoration:BoxDecoration(
                    borderRadius:BorderRadius.circular(18.0*u),
                    gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
                      colors:[Color(0xFF8E6A99),Color(0xFFD9C4E0)])))),
                Positioned(left: 16.0*u, top: 28.0*u, width: 300.0*u,
                  child: _collageParagraph('Warm hands, loose shoulders. Our knit half-zips hold heat without extra bulk, so you stay quick through the coldest sessions', 13.0*u)),
                _positionedCrop(phone, u, w, 14,150,108,164,
                    const Rect.fromLTWH(1036,28,982,982), const Offset(.5,.3)),
                _positionedCrop(phone, u, w, 130,190,230,324,
                    const Rect.fromLTWH(29,28,982,982), const Offset(.5,.2)),
                _positionedCrop(phone, u, w, 24,500,126,168,
                    const Rect.fromLTWH(29,1036,982,982), const Offset(.5,.45)),
                Positioned(left: 8.0*u, top: 318.0*u, child: _outlinedWord(80.0*u, 370.0*u, true)),
                Positioned(left: 172.0*u, top: 560.0*u, width: 180.0*u,
                  child: _collageParagraph('Brushed fleece for every body—made for icy mornings and warm evenings.',13.0*u)),
              ] else ...[
                Positioned(left:514.0*u,top:135.0*u,width:380.0*u,height:534.0*u,
                  child:DecoratedBox(decoration:BoxDecoration(
                    borderRadius:BorderRadius.circular(24.0*u),
                    gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
                      colors:[Color(0xFF8E6A99),Color(0xFFD9C4E0)])))),
                Positioned(left: 1058.0*u, top: 122.0*u, width: 250.0*u,
                  child: _collageParagraph('Warm hands, loose shoulders. Our knit half-zips hold heat without extra bulk, so you stay quick through the coldest sessions',14.0*u)),
                _positionedCrop(phone,u,w,80,135,218,287,
                    const Rect.fromLTWH(1036,28,982,982),const Offset(.5,.3)),
                _positionedCrop(phone,u,w,1079,395,212,281,
                    const Rect.fromLTWH(29,1036,982,982),const Offset(.5,.45)),
                Positioned(left: 12.0*u, top: 305.0*u, child: _outlinedWord(287.0*u,1384.0*u,false)),
                _positionedCrop(phone,u,w,514,135,380,534,
                    const Rect.fromLTWH(29,28,982,982),const Offset(.5,.2),radius:24.0*u),
                Positioned(left:80.0*u,top:665.0*u,width:205.0*u,
                  child:_collageParagraph('Brushed fleece for every body—made for icy mornings and warm evenings.',14.0*u)),
              ],
              Positioned.fill(child: IgnorePointer(child: AnimatedOpacity(
                opacity: _collageVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                child: const SizedBox.shrink(),
              ))),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _positionedCrop(bool phone,double u,double width,double x,double y,double cw,double ch,Rect cell,Offset focal,{double radius=14}) =>
    Positioned(left:x*u,top:y*u,width:cw*u,height:ch*u,
      child: AnimatedOpacity(
        opacity: _collageVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: ClipRRect(borderRadius:BorderRadius.circular(radius*u),
          child:_sheetCrop(_collageAsset,2048,2048,cell,focal,fallback:_fallback)),
      ));

  Widget _collageParagraph(String text,double size) => Text(text,
      style:_archivo(size,color:_muted,height:1.43,spacing:-.01*size));

  Widget _outlinedWord(double size,double width,bool phone) => SizedBox(
    width:width,height:size*1.05,
    child:FittedBox(fit:BoxFit.fill,alignment:Alignment.centerLeft,
      child:Text('WORKOUT',style:_archivo(size,weight:FontWeight.w300,color:Colors.transparent,spacing:0)
          .copyWith(foreground:Paint()..style=PaintingStyle.stroke..strokeWidth=(phone?1.0.0:1.0.6)..color=_line))),
  );

  Widget _freshFits(bool phone,double u,Size media) {
    final height=(phone?676.0:956.0)*u;
    final cardW=(phone?300.0:503.0)*u;
    final cardH=(phone?417.0:699.0)*u;
    final top=(phone?118.0:73.0)*u;
    final double left=(media.width-cardW)/2;
    return SizedBox(
      height:height,
      child:Padding(
        padding:EdgeInsets.fromLTRB(0,16.0*u,0,phone?0.0:16.0.0*u),
        child:_panel(phone:phone,u:u,color:_panel2,height:height-(phone?16.0:32.0)*u,
          child:LayoutBuilder(builder:(context,box){
            return Stack(clipBehavior:Clip.hardEdge,children:[
              Positioned(left:0,right:0,top:(phone?22.0:146.0)*u,
                child:_marqueeRow('FRESH FITS FOR',u,phone,0)),
              Positioned(left:0,right:0,top:(phone?552.0:646.0)*u,
                child:_marqueeRow('YOUR NEXT WORKOUT',u,phone,1)),
              Positioned(left:(box.maxWidth-cardW)/2,top:top,width:cardW,height:cardH,
                child:_marqueeCard(u,phone)),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _marqueeRow(String text,double u,bool phone,int row) {
    final movement=(_scrollOffset*.45 + _marquee.value*300.0*u)%(1200.0*u);
    return Transform.translate(
      offset:Offset(row==0?movement-1200.0*u:-movement-6.0*u,0),
      child: Text(List.filled(6,text).join('     '),
        maxLines:1,softWrap:false,
        style:_archivo((phone?76.0:140.0)*u,weight:FontWeight.w400,color:const Color(0xFFCDBFD3),spacing:-.01*140.0*u)),
    );
  }

  Widget _marqueeCard(double u,bool phone) => ClipRRect(
    borderRadius:BorderRadius.circular((phone?18.0:24.0)*u),
    child:Stack(fit:StackFit.expand,children:[
      const DecoratedBox(decoration:BoxDecoration(
        gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
          colors:[Color(0xFFBA8FC7),Color(0xFFD8C0E1),Color(0xFFE7D7EC)],
          stops:[0,.55,1]))),
      for(int i=0;i<4;i++)
        AnimatedOpacity(
          opacity:_look==i?1.0:0.0,
          duration:const Duration(milliseconds:200),
          child:_sheetCrop(_marqueeAsset,1744,2336,
            [const Rect.fromLTWH(0,0,866,1159),const Rect.fromLTWH(878,0,866,1159),const Rect.fromLTWH(0,1172,866,1164),const Rect.fromLTWH(878,1172,866,1164)][i],
            const Offset(.5,1),fallback:_fallback),
        ),
      Positioned(left:16.0*u,right:16.0*u,top:16.0*u,height:(phone?140.0:360.0)*u,
        child:DecoratedBox(decoration:BoxDecoration(
          borderRadius:BorderRadius.vertical(top:Radius.circular((phone?140.0:235.0)*u)),
          gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:[Color(0x29FFFFFF),Color(0x1AFFFFFF),Colors.transparent])))),
      Positioned(top:(phone?34.0:59.0)*u,left:0,right:0,
        child:Column(children:[
          Container(height:(phone?20.0:23.0)*u,padding:EdgeInsets.symmetric(horizontal:14.0*u),
            alignment:Alignment.center,
            decoration:BoxDecoration(color:_pill,borderRadius:BorderRadius.circular(99)),
            child:Text('LEVEL UP',style:_archivo((phone?10.0:12.0)*u,weight:FontWeight.w500,color:const Color(0xFFF3E6F6)))),
          SizedBox(height:(phone?9.0:14.0)*u),
          _headlineLine('WITH THE LATEST IN',phone?21.0*u:41.0*u,u,weight:FontWeight.w800),
          _headlineLine('WORKOUT WEAR',phone?27.0*u:41.0*u,u,weight:FontWeight.w800,stencil:true),
        ])),
    ]),
  );

  Widget _safeImage(String path,{BoxFit fit=BoxFit.cover,Widget? fallback}) => Image.asset(
    path,fit:fit,width:double.infinity,height:double.infinity,
    errorBuilder:(context,error,stack)=>fallback??Container(color:_fallback),
  );

  Widget _sheetCrop(String path,double sheetW,double sheetH,Rect cell,Offset focal,{Color fallback=_fallback}) =>
    LayoutBuilder(builder:(context,box){
      final ew=box.maxWidth,eh=box.maxHeight;
      if(ew<=0||eh<=0)return const SizedBox.shrink();
      final double s=math.max(ew/cell.width,eh/cell.height).toDouble();
      final imageW=sheetW*s,imageH=sheetH*s;
      final left=-(cell.left*s)-(cell.width*s-ew)*focal.dx;
      final top=-(cell.top*s)-(cell.height*s-eh)*focal.dy;
      return ClipRect(child:Stack(children:[
        Positioned.fill(child:ColoredBox(color:fallback)),
        Positioned(left:left,top:top,width:imageW,height:imageH,
          child:Image.asset(path,fit:BoxFit.fill,
            errorBuilder:(context,error,stack)=>SizedBox(width:imageW,height:imageH,child:ColoredBox(color:fallback)))),
      ]));
    });
}

class _NotchPainter extends CustomPainter {
  const _NotchPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas,Size size){
    final p=Path()
      ..moveTo(0,0)..cubicTo(size.width*.061,0,size.width*.082,.1*size.height,size.width*.107,.36*size.height)
      ..lineTo(size.width*.139,.72*size.height)
      ..cubicTo(size.width*.157,.92*size.height,size.width*.175,size.height,size.width*.207,size.height)
      ..lineTo(size.width*.793,size.height)
      ..cubicTo(size.width*.825,size.height,size.width*.843,.92*size.height,size.width*.861,.72*size.height)
      ..lineTo(size.width*.893,.36*size.height)
      ..cubicTo(size.width*.918,.1*size.height,size.width*.939,0,size.width,0)
      ..close();
    canvas.drawPath(p,Paint()..color=color);
  }
  @override
  bool shouldRepaint(covariant _NotchPainter old)=>old.color!=color;
}

class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=Colors.white.withOpacity(.75)..strokeWidth=1.1..style=PaintingStyle.stroke;
    final start=Offset(size.width*.5,size.height*.66);
    for(final end in [Offset(0,size.height*.325),Offset(0,size.height*.509),Offset(size.width*.064,size.height),Offset(size.width,size.height*.325),Offset(size.width,size.height*.509),Offset(size.width*.936,size.height)]){
      canvas.drawLine(start,end,p);
    }
  }
  @override
  bool shouldRepaint(covariant _RaysPainter old)=>false;
}

class _AthletePlaceholder extends StatelessWidget {
  const _AthletePlaceholder({required this.scale});
  final double scale;
  @override
  Widget build(BuildContext context)=>Stack(alignment:Alignment.topCenter,children:[
    Container(width:310*scale,height:420*scale,decoration:BoxDecoration(
      borderRadius:BorderRadius.vertical(top:Radius.circular(150*scale)),
      gradient:const LinearGradient(colors:[Color(0xFF8E6A99),Color(0xFFD9C4E0)]))),
    Positioned(top:25*scale,child:Container(width:130*scale,height:155*scale,
      decoration:BoxDecoration(color:const Color(0xFF3A263E),borderRadius:BorderRadius.circular(70*scale)))),
    Positioned(top:175*scale,child:Container(width:300*scale,height:250*scale,
      decoration:BoxDecoration(color:const Color(0xFF9E78A9),borderRadius:BorderRadius.vertical(top:Radius.circular(90*scale))))),
  ]);
}
