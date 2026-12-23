// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:maha_pharmacy/main.dart';
import 'package:maha_pharmacy/state/app_state.dart';
import 'package:maha_pharmacy/state/cart_state.dart';
import 'package:maha_pharmacy/state/catalog_state.dart';
import 'package:maha_pharmacy/state/order_state.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AppState()),
          ChangeNotifierProvider(create: (_) => CartState()),
          ChangeNotifierProvider(create: (_) => CatalogState()),
          ChangeNotifierProvider(create: (_) => OrderState()),
        ],
        child: const MahaPharmacyApp(),
      ),
    );
    expect(find.byType(MahaPharmacyApp), findsOneWidget);
  });
}
