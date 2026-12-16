import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FycoContent {
  static const Map<String, String> defaultImages = {
    'hero': 'assets/images/hero.jpeg',
    'panelBack': 'assets/images/gallery5.jpeg',
    'panelFront': 'assets/images/front.jpeg',
    'colorMilk': 'assets/images/whitepose.jpeg',
    'colorChocolate': 'assets/images/marronback.jpeg',
    'colorPink': 'assets/images/pinkfront.jpeg',
    'gallery1': 'assets/images/gallery1.jpeg',
    'gallery2': 'assets/images/gallery2.jpeg',
    'gallery3': 'assets/images/pink.jpeg',
    'gallery4': 'assets/images/gallery4.jpeg',
    'productMilkFront': 'assets/images/whitefront.jpeg',
    'productMilkBack': 'assets/images/whiteback.jpeg',
    'productChocolateFront': 'assets/images/marronfront.jpeg',
    'productChocolateBack': 'assets/images/marronback.jpeg',
    'productPinkFront': 'assets/images/pinkfront.jpeg',
    'productPinkBack': 'assets/images/pinkback.jpeg',
  };

  static const Map<String, String> defaultTexts = {
    'heroEyebrow': 'THE SCULPT COLLECTION',
    'heroTitle': 'FORM. FREEDOM.',
    'heroDescription': 'Designed to move with you. Made to make a statement.',
    'heroButton': 'SHOP THE JUMPSUIT',
    'heroMobileButton': 'ACHETEZ MAINTENANT',
    'heroDesktopDescription': 'The FYCO Sculpt Jumpsuit. Designed to move with you, made to make a statement.',
    'panelBackEyebrow': 'VUE DE DOS',
    'panelBackTitle': 'Dos Nu Signature',
    'panelBackDescription': 'Une ouverture en V qui dévoile et sublime votre dos.',
    'panelFrontEyebrow': 'VUE DE FACE',
    'panelFrontTitle': 'Galbe & Maintien',
    'panelFrontDescription': 'Des lignes de contour pensées pour dessiner et sublimer naturellement votre silhouette.',
    'colorsEyebrow': 'PALETTE EXCLUSIVE',
    'colorsTitle': 'Trois couleurs iconiques',
    'galleryEyebrow': 'GALLERIE',
    'galleryTitle': 'Vos look FYCO',
    'galleryTag1': '01 / CONTRASTE',
    'galleryCaption1': 'Compression sculptante',
    'galleryTag2': '02 / DOS OUVERT',
    'galleryCaption2': 'Lignes architecturales',
    'galleryTag3': '03 / ÉNERGIE',
    'galleryCaption3': 'Nuance Rose Éclatant',
    'galleryTag4': '04 / PROFONDEUR',
    'galleryCaption4': 'Édition Chocolat Intense',
    'faqEyebrow': 'QUESTIONS & RÉPONSES',
    'faqTitle': 'Tout Ce qu’il Faut Savoir',
    'productEyebrow': 'FYCO / PIÈCE MAÎTRESSE',
    'productName': 'FYCO Sculpt Jumpsuit',
    'productDescription': 'Une silhouette sublimée, des lignes sculptantes et un dos nu signature.',
    'feature1Title': 'Effet Sculptant', 'feature1Description': 'Des lignes sculptantes qui épousent et subliment vos courbes.',
    'feature2Title': 'Dos Nu Signature', 'feature2Description': 'Une découpe élégante qui dévoile et met en valeur votre dos.',
    'feature3Title': 'Douceur au Toucher', 'feature3Description': 'Une matière douce et agréable à porter au quotidien.',
    'feature4Title': 'Paiement à la Livraison', 'feature4Description': 'Payez en espèces à la réception de votre commande au Maroc.',
    'faqQuestion1': 'Quels sont les délais de livraison au Maroc ?', 'faqAnswer1': 'Livraison à Casablanca sous 24h et dans toutes les autres villes du Maroc sous 48h.',
    'faqQuestion2': 'Comment s’effectue le paiement à la livraison ?', 'faqAnswer2': 'Vous ne payez rien en ligne. Vous réglez directement le livreur en espèces dès réception et vérification de votre colis.',
    'faqQuestion3': 'Quelqu’un me contacte-t-il avant l’expédition ?', 'faqAnswer3': 'Oui. Notre équipe vous appelle directement sur votre mobile pour confirmer votre taille, la couleur et l’adresse exacte avant l’envoi.',
    'faqQuestion4': 'Comment suivre l’acheminement de ma commande ?', 'faqAnswer4': 'Utilisez votre code FYCO avec le bouton « Suivre ma commande » en haut du site pour consulter l’état en temps réel.',
  };

  static String image(Map<String, dynamic> data, String key) {
    final images = (data['images'] as Map?)?.cast<String, dynamic>() ?? {};
    final value = images[key]?.toString().trim() ?? '';
    return value.isNotEmpty ? value : defaultImages[key] ?? '';
  }

  static String text(Map<String, dynamic> data, String key) =>
      (data['texts'] as Map?)?.cast<String, dynamic>()[key]?.toString() ?? defaultTexts[key] ?? '';
}

class AdminContentScreen extends StatefulWidget {
  const AdminContentScreen({super.key});

  @override
  State<AdminContentScreen> createState() => _AdminContentScreenState();
}

class _AdminContentScreenState extends State<AdminContentScreen> {
  final _images = <String, TextEditingController>{};
  final _texts = <String, TextEditingController>{};
  final _price = TextEditingController(text: '449');
  final _oldPrice = TextEditingController(text: '600');
  final Map<String, bool> _uploadingImages = {};
  final Map<String, List<TextEditingController>> _productGalleries = {};
  final Map<String, bool> _uploadingGallery = {};
  static const _productColors = <String, String>{
    'milk-white': 'Blanc Lait',
    'chocolate': 'Chocolat',
    'vibrant-pink': 'Vibrant Pink',
  };
  static const _galleryDefaults = <String, List<String>>{
    'milk-white': ['productMilkFront', 'productMilkBack'],
    'chocolate': ['productChocolateFront', 'productChocolateBack'],
    'vibrant-pink': ['productPinkFront', 'productPinkBack'],
  };
  bool _loading = true;
  bool _saving = false;
  bool _admin = false;
  String? _error;

  static const _imageLabels = <String, String>{
    'hero': 'Homepage · Main hero photograph',
    'panelBack': 'Homepage · Back-view feature panel',
    'panelFront': 'Homepage · Front-view feature panel',
    'colorMilk': 'Homepage · Blanc Lait color card',
    'colorChocolate': 'Homepage · Chocolat color card',
    'colorPink': 'Homepage · Éclatant / Pink color card',
    'gallery1': 'Homepage · Lookbook image 01',
    'gallery2': 'Homepage · Lookbook image 02',
    'gallery3': 'Homepage · Lookbook image 03',
    'gallery4': 'Homepage · Lookbook image 04',
  };

  static const _textLabels = <String, String>{
    'heroEyebrow': 'Hero · Small heading / eyebrow',
    'heroTitle': 'Hero · Main title',
    'heroDescription': 'Hero · Mobile subtitle',
    'heroDesktopDescription': 'Hero · Desktop description',
    'heroButton': 'Hero · Desktop button label',
    'heroMobileButton': 'Hero · Mobile button label',
    'panelBackEyebrow': 'Feature panel · Back-view label',
    'panelBackTitle': 'Feature panel · Back-view title',
    'panelBackDescription': 'Feature panel · Back-view description',
    'panelFrontEyebrow': 'Feature panel · Front-view label',
    'panelFrontTitle': 'Feature panel · Front-view title',
    'panelFrontDescription': 'Feature panel · Front-view description',
    'colorsEyebrow': 'Colors section · Small heading',
    'colorsTitle': 'Colors section · Main title',
    'galleryEyebrow': 'Lookbook · Small heading',
    'galleryTitle': 'Lookbook · Main title',
    'galleryTag1': 'Lookbook 01 · Tag',
    'galleryCaption1': 'Lookbook 01 · Caption',
    'galleryTag2': 'Lookbook 02 · Tag',
    'galleryCaption2': 'Lookbook 02 · Caption',
    'galleryTag3': 'Lookbook 03 · Tag',
    'galleryCaption3': 'Lookbook 03 · Caption',
    'galleryTag4': 'Lookbook 04 · Tag',
    'galleryCaption4': 'Lookbook 04 · Caption',
    'faqEyebrow': 'FAQ · Small heading',
    'faqTitle': 'FAQ · Main title',
    'productEyebrow': 'Product page · Small heading',
    'productName': 'Product page · Product title',
    'productDescription': 'Product page · Product description',
    'feature1Title': 'Details · Feature 1 title', 'feature1Description': 'Details · Feature 1 description',
    'feature2Title': 'Details · Feature 2 title', 'feature2Description': 'Details · Feature 2 description',
    'feature3Title': 'Details · Feature 3 title', 'feature3Description': 'Details · Feature 3 description',
    'feature4Title': 'Details · Feature 4 title', 'feature4Description': 'Details · Feature 4 description',
    'faqQuestion1': 'FAQ · Question 1', 'faqAnswer1': 'FAQ · Answer 1',
    'faqQuestion2': 'FAQ · Question 2', 'faqAnswer2': 'FAQ · Answer 2',
    'faqQuestion3': 'FAQ · Question 3', 'faqAnswer3': 'FAQ · Answer 3',
    'faqQuestion4': 'FAQ · Question 4', 'faqAnswer4': 'FAQ · Answer 4',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Please sign in with your administrator account.');
      final token = await user.getIdTokenResult(true);
      if (token.claims?['admin'] != true) throw Exception('This account does not have administrator access.');
      final results = await Future.wait([
        FirebaseFirestore.instance.collection('storefront_content').doc('main').get(),
        FirebaseFirestore.instance.collection('store_products').doc('sculpt-jumpsuit').get(),
      ]);
      final content = results[0].data() ?? <String, dynamic>{};
      final product = results[1].data() ?? <String, dynamic>{};
      final savedImages = (content['images'] as Map?)?.cast<String, dynamic>() ?? {};
      final savedTexts = (content['texts'] as Map?)?.cast<String, dynamic>() ?? {};
      final savedGalleries = (content['productGalleries'] as Map?)?.cast<String, dynamic>() ?? {};
      for (final entry in _productColors.entries) {
        final saved = (savedGalleries[entry.key] as List?)?.map((e) => e.toString()).toList();
        final values = saved != null && saved.isNotEmpty
            ? saved
            : (_galleryDefaults[entry.key] ?? []).map((key) => FycoContent.defaultImages[key] ?? '').toList();
        _productGalleries[entry.key] = values.map((url) => TextEditingController(text: url)).toList();
      }
      for (final key in _imageLabels.keys) {
        final value = savedImages[key]?.toString() ?? '';
        _images[key] = TextEditingController(text: value);
      }
      for (final key in _textLabels.keys) {
        _texts[key] = TextEditingController(text: savedTexts[key]?.toString() ?? FycoContent.defaultTexts[key] ?? '');
      }
      _price.text = (product['priceMad'] ?? 449).toString();
      _oldPrice.text = (product['originalPriceMad'] ?? 600).toString();
      if (mounted) setState(() { _admin = true; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _loading = false; });
    }
  }

  @override
  void dispose() {
    for (final c in _images.values) { c.dispose(); }
    for (final c in _texts.values) { c.dispose(); }
    for (final list in _productGalleries.values) {
      for (final c in list) { c.dispose(); }
    }
    _price.dispose();
    _oldPrice.dispose();
    super.dispose();
  }

  Future<void> _uploadImage(String key) async {
    try {
      setState(() { _uploadingImages[key] = true; _error = null; });
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length >= 10 * 1024 * 1024) throw Exception('Choose an image smaller than 10 MB.');
      final extension = picked.name.contains('.') ? picked.name.split('.').last.toLowerCase() : 'jpg';
      final ref = FirebaseStorage.instance.ref().child('storefront/${key}_${DateTime.now().millisecondsSinceEpoch}.$extension');
      final upload = await ref.putData(bytes, SettableMetadata(contentType: picked.mimeType ?? 'image/jpeg'));
      final url = await upload.ref.getDownloadURL();
      if (mounted) {
        _images[key]!.text = url;
        await FirebaseFirestore.instance.collection('storefront_content').doc('main').set({
          'images': {key: url},
          'updatedAt': FieldValue.serverTimestamp(),
          'updatedBy': FirebaseAuth.instance.currentUser?.uid,
        }, SetOptions(merge: true));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_imageLabels[key]} uploaded and published.')));
        setState(() {});
      }
    } on FirebaseException catch (e) {
      if (mounted) setState(() => _error = 'Firebase Storage error (${e.code}): ${e.message ?? e.toString()}');
    } catch (e) {
      if (mounted) setState(() => _error = 'Image upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploadingImages[key] = false);
    }
  }

  Future<void> _uploadGalleryImage(String colorId, int index) async {
    final uploadKey = '$colorId-$index';
    try {
      setState(() { _uploadingGallery[uploadKey] = true; _error = null; });
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.length >= 10 * 1024 * 1024) {
        throw Exception('Choose an image smaller than 10 MB.');
      }
      final extension = picked.name.contains('.') ? picked.name.split('.').last.toLowerCase() : 'jpg';
      final ref = FirebaseStorage.instance.ref().child('storefront/product_${colorId}_${DateTime.now().millisecondsSinceEpoch}.$extension');
      final upload = await ref.putData(bytes, SettableMetadata(contentType: picked.mimeType ?? 'image/jpeg', cacheControl: 'public,max-age=31536000'));
      final url = await upload.ref.getDownloadURL();
      final controllers = _productGalleries[colorId]!;
      controllers[index].text = url;
      await FirebaseFirestore.instance.collection('storefront_content').doc('main').set({
        'productGalleries': {colorId: controllers.map((c) => c.text.trim()).where((v) => v.isNotEmpty).toList()},
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Image ${index + 1} · ${_productColors[colorId]} uploaded and published.')));
      }
    } on FirebaseException catch (e) {
      if (mounted) setState(() => _error = 'Firebase Storage error (${e.code}): ${e.message ?? e.toString()}');
    } catch (e) {
      if (mounted) setState(() => _error = 'Product image upload failed: $e');
    } finally {
      if (mounted) setState(() => _uploadingGallery[uploadKey] = false);
    }
  }

  void _addGalleryImage(String colorId) {
    setState(() => _productGalleries[colorId]!.add(TextEditingController()));
  }

  void _removeGalleryImage(String colorId, int index) {
    final controllers = _productGalleries[colorId]!;
    if (controllers.length <= 1) return;
    controllers.removeAt(index).dispose();
    FirebaseFirestore.instance.collection('storefront_content').doc('main').set({
      'productGalleries': {colorId: controllers.map((c) => c.text.trim()).where((v) => v.isNotEmpty).toList()},
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).catchError((e) {
      if (mounted) setState(() => _error = 'Could not update product gallery: $e');
    });
    setState(() {});
  }

  Widget _galleryPreview(TextEditingController controller) => AnimatedBuilder(
    animation: controller,
    builder: (_, __) {
      final value = controller.text.trim();
      if (value.isEmpty) return Container(color: const Color(0xFFF2EEE8), alignment: Alignment.center, child: const Icon(Icons.image_outlined, color: Colors.black38));
      final image = value.startsWith('http://') || value.startsWith('https://')
          ? Image.network(value, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined))
          : Image.asset(value, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined));
      return ClipRRect(borderRadius: BorderRadius.circular(6), child: SizedBox(width: 64, height: 64, child: image));
    },
  );

  Widget _productGalleryEditor(String colorId, String colorName) {
    final controllers = _productGalleries[colorId]!;
    return _section('Product page · $colorName gallery', 'Add as many photos as you need for this colour. Uploads publish immediately; remove any image you no longer want.', [
      for (var i = 0; i < controllers.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: TextField(
              controller: controllers[i],
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: 'Image ${i + 1} · $colorName', hintText: 'Paste an image URL (https://...)', border: const OutlineInputBorder(), isDense: true),
              onChanged: (_) => setState(() {}),
            )),
            const SizedBox(width: 8),
            SizedBox(height: 48, child: OutlinedButton.icon(
              onPressed: _uploadingGallery['$colorId-$i'] == true ? null : () => _uploadGalleryImage(colorId, i),
              icon: _uploadingGallery['$colorId-$i'] == true
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload_file_outlined),
              label: Text(_uploadingGallery['$colorId-$i'] == true ? 'Uploading…' : 'Upload'),
            )),
            SizedBox(width: 64, height: 64, child: _galleryPreview(controllers[i])),
            IconButton(tooltip: 'Remove image', onPressed: controllers.length <= 1 ? null : () => _removeGalleryImage(colorId, i), icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
          ]),
        ),
      Align(alignment: Alignment.centerLeft, child: OutlinedButton.icon(onPressed: () => _addGalleryImage(colorId), icon: const Icon(Icons.add), label: const Text('Add another image'))),
    ]);
  }

  Future<void> _save() async {
    final price = int.tryParse(_price.text.trim());
    final oldPrice = int.tryParse(_oldPrice.text.trim());
    if (price == null || oldPrice == null || price < 0 || oldPrice < 0) {
      setState(() => _error = 'Enter valid prices in MAD.');
      return;
    }
    for (final entry in _images.entries) {
      final value = entry.value.text.trim();
      if (value.isNotEmpty && !value.startsWith('https://') && !value.startsWith('http://')) {
        setState(() => _error = 'Image fields must contain a full http:// or https:// image URL. Leave a field empty to keep its original image.');
        return;
      }
    }
    for (final gallery in _productGalleries.values) {
      for (final controller in gallery) {
        final value = controller.text.trim();
        if (value.isNotEmpty && !value.startsWith('https://') && !value.startsWith('http://') && !value.startsWith('assets/')) {
          setState(() => _error = 'Product gallery entries must be an image URL or an assets/ path.');
          return;
        }
      }
    }
    setState(() { _saving = true; _error = null; });
    try {
      await FirebaseFirestore.instance.collection('storefront_content').doc('main').set({
        'images': {for (final e in _images.entries) if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim()},
        'texts': {for (final e in _texts.entries) e.key: e.value.text.trim()},
        'productGalleries': {
          for (final entry in _productGalleries.entries)
            entry.key: entry.value.map((c) => c.text.trim()).where((v) => v.isNotEmpty).toList(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      }, SetOptions(merge: true));
      await FirebaseFirestore.instance.collection('store_products').doc('sculpt-jumpsuit').set({
        'productId': 'sculpt-jumpsuit',
        'name': _texts['productName']!.text.trim(),
        'tagline': _texts['productDescription']!.text.trim(),
        'priceMad': price,
        'originalPriceMad': oldPrice,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Store content and pricing saved.')));
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not save: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _section(String title, String subtitle, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEAE4DC))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF171717))),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: Color(0xFF77736F), fontSize: 12)),
      const SizedBox(height: 18),
      ...children,
    ]),
  );

  Widget _textField(String key) => Padding(
    padding: const EdgeInsets.only(bottom: 13),
    child: TextField(controller: _texts[key], minLines: 1, maxLines: 3, style: const TextStyle(color: Color(0xFF171717)), decoration: InputDecoration(labelStyle: const TextStyle(color: Color(0xFF4B4642)), labelText: _textLabels[key], border: const OutlineInputBorder())),
  );

  Widget _imageField(String key) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(_imageLabels[key]!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      const SizedBox(height: 7),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: TextField(controller: _images[key], keyboardType: TextInputType.url, style: const TextStyle(color: Color(0xFF171717)), decoration: const InputDecoration(hintStyle: TextStyle(color: Color(0xFF77736F)), hintText: 'Paste an image URL (https://...)', border: OutlineInputBorder(), isDense: true))),
        const SizedBox(width: 6),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: _uploadingImages[key] == true ? null : () => _uploadImage(key),
            icon: _uploadingImages[key] == true
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.upload_file_outlined),
            label: Text(_uploadingImages[key] == true ? 'Uploading…' : 'Upload from device'),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(width: 82, height: 64, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: AnimatedBuilder(
          animation: _images[key]!,
          builder: (_, __) {
            final url = _images[key]!.text.trim();
            return url.isEmpty ? Container(color: const Color(0xFFF2EEE8), alignment: Alignment.center, child: const Icon(Icons.image_outlined, color: Colors.black38))
              : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFF2EEE8), alignment: Alignment.center, child: const Icon(Icons.broken_image_outlined)));
          },
        ))),
      ]),
      const SizedBox(height: 4),
      const Text('Leave empty to keep the current original image.', style: TextStyle(fontSize: 11, color: Color(0xFF77736F))),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!_admin) return Scaffold(appBar: AppBar(title: const Text('Store content')), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error ?? 'Administrator access required.'))));
    return Scaffold(
      backgroundColor: const Color(0xFFF6F3EE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Store content studio'),
        actions: [TextButton.icon(onPressed: _saving ? null : _save, icon: const Icon(Icons.save_outlined), label: const Text('Save all')), const SizedBox(width: 14)],
      ),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        const Text('CONTROL YOUR STOREFRONT', style: TextStyle(color: Color(0xFF8D514C), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 8),
        const Text('Images, words & pricing', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -1, color: Color(0xFF171717))),
        const SizedBox(height: 6),
        const Text('Every field is labelled by its exact page and section. Your current storefront stays unchanged until you save new values.', style: TextStyle(color: Color(0xFF55514D), height: 1.5)),
        if (_error != null) Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFFFEEEE), border: Border.all(color: const Color(0xFFE6A4A4)), borderRadius: BorderRadius.circular(8)),
          child: SelectableText(_error!, style: const TextStyle(color: Color(0xFF9B1C1C), fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 20),
        _section('Pricing control', 'The current selling price and crossed-out previous price shown on the product page.', [
          Row(children: [
            Expanded(child: TextField(controller: _price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Current price (MAD)', border: OutlineInputBorder()))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _oldPrice, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Previous / original price (MAD)', border: OutlineInputBorder()))),
          ]),
        ]),
        _section('Homepage images', 'Upload a replacement directly from your device. Successful uploads are published immediately; original images stay active until replaced.', _imageLabels.keys.map(_imageField).toList()),
        for (final entry in _productColors.entries) _productGalleryEditor(entry.key, entry.value),
        _section('Headings, titles & copy', 'Edit the hero, homepage sections, lookbook and product-page text.', _textLabels.keys.map(_textField).toList()),
        SizedBox(height: 54, child: ElevatedButton.icon(onPressed: _saving ? null : _save, icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save), label: Text(_saving ? 'Saving…' : 'SAVE ALL STORE CHANGES'))),
        const SizedBox(height: 40),
      ]),
    );
  }
}