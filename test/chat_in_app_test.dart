import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campustrade_upi_yptk/main.dart';
import 'package:campustrade_upi_yptk/screens/admin_cms_screen.dart';
import 'package:campustrade_upi_yptk/screens/auth_screen.dart';
import 'package:campustrade_upi_yptk/screens/chat_inbox_screen.dart';
import 'package:campustrade_upi_yptk/screens/chat_room_screen.dart';
import 'package:campustrade_upi_yptk/screens/order_detail_screen.dart';
import 'package:campustrade_upi_yptk/screens/product_detail_screen.dart';
import 'package:campustrade_upi_yptk/state/app_state.dart';
import 'package:campustrade_upi_yptk/theme/swiss_theme.dart';

void main() {
  testWidgets(
    'Guest tapping Chat Inbox redirects to AuthScreen',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = CampusTradeState();
      await tester.pumpWidget(CampusTradeApp(appState: state));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Pesan In-App'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.byType(ChatInboxScreen), findsNothing);
    },
  );

  testWidgets(
    'Product detail Chat Penjual opens in-app ChatRoomScreen and sends messages',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = CampusTradeState();
      state.login('okta_kr', 'password');

      // Product #1 is owned by iqbal_m (id: 1), so okta_kr (id: 2) can chat seller
      final product = state.findProductById(1)!;
      await tester.pumpWidget(
        MaterialApp(
          theme: SwissTheme.lightTheme,
          home: ProductDetailScreen(appState: state, product: product),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Chat Penjual'));
      await tester.pumpAndSettle();

      expect(find.byType(ChatRoomScreen), findsOneWidget);
      expect(find.text(product.namaBarang), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'Halo, apakah kasur masih bisa COD besok sore di UCC?',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim'));
      await tester.pumpAndSettle();

      expect(
        find.text('Halo, apakah kasur masih bisa COD besok sore di UCC?'),
        findsOneWidget,
      );

      // Seller cannot start a product chat with themselves
      final ownProduct = state.findProductById(2)!;
      expect(state.validateProductChat(ownProduct), isNotNull);
    },
  );

  testWidgets(
    'OrderDetailScreen opens in-app Rekber Admin chat and Admin CMS shows it in Chat tab',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = CampusTradeState();
      state.login('iqbal_m', 'password');

      await tester.pumpWidget(
        MaterialApp(
          theme: SwissTheme.lightTheme,
          home: OrderDetailScreen(appState: state, orderId: 2),
        ),
      );
      await tester.pumpAndSettle();

      final chatAdminBtn = find.text('Chat Tim Rekber Admin');
      expect(chatAdminBtn, findsOneWidget);
      expect(find.text('Chat Penjual In-App'), findsOneWidget);

      await tester.ensureVisible(chatAdminBtn);
      await tester.pumpAndSettle();
      await tester.tap(chatAdminBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ChatRoomScreen), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Saya sudah stand by di gerbang Kos Melati ya Admin.',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kirim'));
      await tester.pumpAndSettle();

      // Switch to Admin CMS and open Chat & Dukungan tab
      state.login('admin', 'password');
      state.navigateTo('admin', adminTab: 'chat');
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('admin_app'),
          theme: SwissTheme.darkAdminTheme,
          home: AdminCmsScreen(appState: state),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chat & Dukungan In-App'), findsOneWidget);
      expect(
        find.textContaining('Saya sudah stand by di gerbang Kos Melati'),
        findsWidgets,
      );
    },
  );

  testWidgets(
    'ChatInboxScreen renders without overflow on mobile and desktop',
    (tester) async {
      final state = CampusTradeState();
      state.login('iqbal_m', 'password');

      for (final size in [const Size(375, 812), const Size(1280, 900)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        await tester.pumpWidget(
          MaterialApp(
            theme: SwissTheme.lightTheme,
            home: ChatInboxScreen(appState: state),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
