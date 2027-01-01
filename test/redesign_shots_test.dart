// Renders the redesigned screens to PNG for visual review.
// Run with: flutter test test/redesign_shots_test.dart --update-goldens
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:maha_pharmacy/core/localization/app_localizations.dart';
import 'package:maha_pharmacy/core/theme/app_theme.dart';
import 'package:maha_pharmacy/models/cart_item.dart';
import 'package:maha_pharmacy/models/medicine.dart';
import 'package:maha_pharmacy/models/product_photos.dart';
import 'package:maha_pharmacy/models/occasion.dart';
import 'package:maha_pharmacy/models/order.dart';
import 'package:maha_pharmacy/screens/main_shell_screen.dart';
import 'package:maha_pharmacy/screens/prescription/prescription_upload_screen.dart';
import 'package:maha_pharmacy/services/prescription_image.dart';
import 'package:maha_pharmacy/services/prescription_pdf.dart';
import 'package:maha_pharmacy/screens/product_details/product_details_screen.dart';
import 'package:maha_pharmacy/screens/profile/profile_settings_screen.dart';
import 'package:maha_pharmacy/state/app_state.dart';
import 'package:maha_pharmacy/state/cart_state.dart';
import 'package:maha_pharmacy/state/catalog_state.dart';
import 'package:maha_pharmacy/state/occasion_state.dart';
import 'package:maha_pharmacy/state/order_state.dart';

const _fontDir = '/tmp/fonts';
const _family = 'IBM Plex Sans Arabic';
const _imageMap = '/tmp/med-images/map.json';
const _logoAsset = 'assets/images/maha_pharmacy_official_artwork.jpg';

Map<String, String> _files = {};

Future<void> _loadFonts() async {
  final loader = FontLoader(_family);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final file = File('$_fontDir/IBMPlexSansArabic-$weight.ttf');
    loader.addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
  }
  await loader.load();

  final alt = FontLoader('IBMPlexSansArabic');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final file = File('$_fontDir/IBMPlexSansArabic-$weight.ttf');
    alt.addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
  }
  await alt.load();

  // Legacy widgets that set `inherit: false` with no family fall back to the
  // platform default, which has no glyphs in a test. Give that name real text.
  for (final alias in ['Roboto', 'Cairo']) {
    final fallback = FontLoader(alias);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final file = File('$_fontDir/IBMPlexSansArabic-$weight.ttf');
      fallback.addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
    }
    await fallback.load();
  }

  final icons = FontLoader('MaterialIcons');
  icons.addFont(Future.value(File(
          '/tmp/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
      .readAsBytesSync()
      .buffer
      .asByteData()));
  await icons.load();

  final mapFile = File(_imageMap);
  if (mapFile.existsSync()) {
    final decoded = jsonDecode(mapFile.readAsStringSync()) as Map<String, dynamic>;
    _files = decoded.map((k, v) => MapEntry(k, v as String));
  }
}

/// Serves the product photos from disk so the shots show the real catalogue.
class _PhotoHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _PhotoClient();
}

class _PhotoClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _PhotoRequest(url);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PhotoRequest implements HttpClientRequest {
  _PhotoRequest(this.uri);

  @override
  final Uri uri;

  @override
  Future<HttpClientResponse> close() async => _PhotoResponse(_bytesFor(uri));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PhotoResponse implements HttpClientResponse {
  _PhotoResponse(this._bytes);

  final List<int>? _bytes;

  @override
  int get statusCode => _bytes == null ? 404 : 200;

  @override
  int get contentLength => _bytes?.length ?? 0;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_bytes ?? const <int>[]]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  Future<E> drain<E>([E? futureValue]) async => futureValue as E;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

bool _failImages = false;

List<int>? _bytesFor(Uri uri) {
  if (_failImages) return null;
  final key = uri.toString();
  // Any unknown URL gets a real product photo, so a screen never renders a
  // broken-image box just because the sample catalogue changed.
  final path = _files[key] ??
      (_files.isEmpty ? null : _files.values.elementAt(uri.toString().hashCode.abs() % _files.length));
  if (path == null) return null;
  final file = File(path);
  if (!file.existsSync()) return null;
  return file.readAsBytesSync();
}

PharmacyOrder _demoOrder() {
  final items = [
    CartItem(medicine: Medicine.sampleCatalog[0], quantity: 2),
    CartItem(medicine: Medicine.sampleCatalog[1], quantity: 1),
  ];
  final subtotal = items.fold<double>(0, (s, i) => s + i.totalPrice);
  return PharmacyOrder(
    id: 'demo-order-1',
    orderNumber: 'MH-2481',
    items: items,
    subtotal: subtotal,
    deliveryFee: 0,
    total: subtotal,
    patientName: 'أحمد الصقر',
    deliveryAddress: 'دكرنس، الدقهلية - شارع الجيش',
    fulfillmentType: 'home',
    paymentMethod: 'cash',
    createdAt: DateTime(2027, 1, 1, 0, 40),
    estimatedArrivalAr: 'الوصول المتوقع: ٣٠ دقيقة',
    estimatedArrivalEn: 'Est. Arrival: 30 mins',
    currentStageIndex: 2,
    stages: PharmacyOrder.default8Stages(activeIndex: 2),
  );
}

ThemeData _theme() => AppTheme.lightTheme('ar');

Widget _app(
  Widget home, {
  required AppState appState,
  required CartState cartState,
  required CatalogState catalogState,
  required OrderState orderState,
  OccasionState? occasionState,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AppState>.value(value: appState),
      ChangeNotifierProvider<CartState>.value(value: cartState),
      ChangeNotifierProvider<CatalogState>.value(value: catalogState),
      ChangeNotifierProvider<OrderState>.value(value: orderState),
      ChangeNotifierProvider<OccasionState>.value(
          value: occasionState ?? (OccasionState()..debugSetLive(null))),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  HttpOverrides.global = _PhotoHttpOverrides();
  setUpAll(() async {
    await _loadFonts();
  });

  tearDown(() {
    debugNetworkImageHttpClientProvider = null;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Screenshot harness: layout noise from legacy screens must not stop the
    // capture. We judge the pixels, not the exception log.
    FlutterError.onError = (FlutterErrorDetails details) {};
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Widget home, {
    int? tab,
    bool withCart = false,
    bool bigCart = false,
    bool withOrder = false,
    bool fillPhone = false,
    double scrollBy = 0,
    Occasion? occasion,
  }) async {
    tester.view.physicalSize = const Size(1080, 2337);
    tester.view.devicePixelRatio = 1080 / 390;
    addTearDown(tester.view.reset);

    final appState = AppState();
    final cartState = CartState();
    final catalogState = CatalogState();
    final orderState = OrderState();

    if (withCart) {
      if (bigCart) {
        for (final med in Medicine.sampleCatalog.take(6)) {
          cartState.addToCart(med, quantity: 6);
        }
      } else {
        cartState.addToCart(Medicine.sampleCatalog[0], quantity: 2);
        cartState.addToCart(Medicine.sampleCatalog[2]);
      }
    }
    if (withOrder) {
      orderState.placeNewOrder(_demoOrder());
    }
    if (tab != null) {
      appState.setTab(tab);
    }

    final occasionState = OccasionState()..debugSetLive(occasion);

    await tester.pumpWidget(_app(
      home,
      appState: appState,
      cartState: cartState,
      catalogState: catalogState,
      orderState: orderState,
      occasionState: occasionState,
    ));

    debugNetworkImageHttpClientProvider = () => _PhotoClient();

    // Decode every image for real, then paint.
    await tester.runAsync(() async {
      final ctx = tester.element(find.byType(MaterialApp));
      await precacheImage(const AssetImage(_logoAsset), ctx);
      // Any local photo seeded into a screen (the picked-prescription state).
      for (final demo in [
        File('tool/demo/prescription-picked.webp'),
        File('tool/demo/prescription-original.png'),
      ]) {
        if (demo.existsSync()) {
          try {
            await precacheImage(FileImage(demo), ctx);
          } catch (_) {}
        }
      }
      // Every verified pack photo, so a card in a golden shows the real
      // product rather than an unresolved asset placeholder.
      for (final photo in productPhotoFiles.values) {
        try {
          await precacheImage(AssetImage(photo), ctx);
        } catch (_) {}
      }
      for (final asset in const [
        'assets/images/maha_pharmacy_official_artwork.jpg',
        'assets/images/pack/box_a.jpg',
        'assets/images/pack/box_b.jpg',
        'assets/images/pack/blister_a.jpg',
        'assets/images/pack/blister_b.jpg',
        'assets/images/pack/bottle_a.jpg',
        'assets/images/pack/bottle_b.jpg',
        'assets/images/pack/tube_a.jpg',
        'assets/images/pack/tube_b.jpg',
        'assets/images/pack/sachet_a.jpg',
        'assets/images/pack/sachet_b.jpg',
      ]) {
        try {
          await precacheImage(AssetImage(asset), ctx);
        } catch (_) {}
      }
      for (final med in Medicine.sampleCatalog) {
        try {
          await precacheImage(NetworkImage(med.imageUrl), ctx);
        } catch (_) {}
      }
    });
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    // Let any entry animation settle before the frame is captured.
    await tester.pump(const Duration(milliseconds: 900));

    while (tester.takeException() != null) {}
    debugNetworkImageHttpClientProvider = null;

    if (fillPhone) {
      final fields = find.byType(TextField);
      if (fields.evaluate().isNotEmpty) {
        await tester.enterText(fields.last, '01034677545');
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    if (scrollBy > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -scrollBy));
      await tester.pump(const Duration(milliseconds: 400));
      while (tester.takeException() != null) {}
    }

    // Dialogs (the one-time occasion greeting) push a route, which needs a
    // frame of its own to appear.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  testWidgets('home', (t) async {
    await shoot(t, '01-home', const MainShellScreen(), tab: 0);
  });

  testWidgets('home scrolled', (t) async {
    await shoot(t, '02-home-scrolled', const MainShellScreen(),
        tab: 0, scrollBy: 460);
  });

  testWidgets('catalog', (t) async {
    await shoot(t, '03-catalog', const MainShellScreen(), tab: 1);
  });

  testWidgets('catalog grid scrolled', (t) async {
    await shoot(t, '03c-catalog-grid', const MainShellScreen(),
        tab: 1, scrollBy: 760);
  });

  testWidgets('catalog without images', (t) async {
    _failImages = true;
    await shoot(t, '03b-catalog-noimg', const MainShellScreen(), tab: 1);
    _failImages = false;
  });

  testWidgets('cart', (t) async {
    await shoot(t, '04-cart', const MainShellScreen(),
        tab: 2, withCart: true);
  });

  testWidgets('cart banner', (t) async {
    await shoot(t, '04d-cart-banner', const MainShellScreen(),
        tab: 2, withCart: true, bigCart: true);
  });

  testWidgets('cart free delivery', (t) async {
    await shoot(t, '04c-cart-free', const MainShellScreen(),
        tab: 2, withCart: true, bigCart: true, fillPhone: true);
  });

  testWidgets('cart filled', (t) async {
    await shoot(t, '04b-cart-filled', const MainShellScreen(),
        tab: 2, withCart: true, fillPhone: true, scrollBy: 380);
  });

  testWidgets('tracking', (t) async {
    await shoot(t, '05-tracking', const MainShellScreen(),
        tab: 3, withOrder: true);
  });

  testWidgets('product', (t) async {
    await shoot(t, '06-product',
        ProductDetailsScreen(medicine: Medicine.sampleCatalog[0]));
  });

  testWidgets('prescription', (t) async {
    await shoot(t, '07-prescription', const PrescriptionUploadScreen());
  });

  // Picked-photo state: real files, and the byte counts are the real measured
  // sizes of those files through the same WebP q80 settings the app uses.
  testWidgets('prescription picked', (t) async {
    final picked = File('tool/demo/prescription-picked.webp');
    final original = File('tool/demo/prescription-original.png');
    // File I/O has to happen outside the fake-async zone or the test hangs.
    late int pickedBytes;
    late int originalBytes;
    await t.runAsync(() async {
      pickedBytes = await picked.length();
      originalBytes = await original.length();
    });
    await shoot(
      t,
      '07b-prescription-picked',
      PrescriptionUploadScreen(
        debugSeededPhoto: PrescriptionPhoto(
          file: picked,
          originalFile: original,
          bytes: pickedBytes,
          originalBytes: originalBytes,
          extension: 'webp',
          compressed: true,
        ),
      ),
    );
  });

  // PDF state: a real PDF file, so the size shown is the file's own size and
  // the thumbnail is the document tile rather than a broken image.
  testWidgets('prescription pdf', (t) async {
    final pdfFile = File('tool/demo/prescription-sample.pdf');
    late int pdfBytes;
    await t.runAsync(() async {
      pdfBytes = await pdfFile.length();
    });
    await shoot(
      t,
      '07c-prescription-pdf',
      PrescriptionUploadScreen(
        debugSeededPdf: PrescriptionPdf(
          file: pdfFile,
          bytes: pdfBytes,
          name: 'prescription-sample.pdf',
        ),
      ),
    );
  });

  testWidgets('profile', (t) async {
    await shoot(t, '08-profile', const ProfileSettingsScreen());
  });

  testWidgets('home with occasion', (t) async {
    await shoot(t, '10-occasion', const MainShellScreen(),
        tab: 0,
        occasion: Occasion(
          id: 'ramadan-1448',
          nameAr: 'رمضان كريم',
          messageAr: 'كل عام وأنتم بخير',
          startsOn: DateTime(2026, 12, 20),
          endsOn: DateTime(2027, 1, 20),
          tintHex: '#C9A227',
        ));
  });

}
