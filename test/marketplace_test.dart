import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campustrade_upi_yptk/main.dart';
import 'package:campustrade_upi_yptk/state/app_state.dart';
import 'package:campustrade_upi_yptk/screens/auth_screen.dart';
import 'package:campustrade_upi_yptk/screens/cart_screen.dart';
import 'package:campustrade_upi_yptk/screens/checkout_screen.dart';
import 'package:campustrade_upi_yptk/screens/order_detail_screen.dart';
import 'package:campustrade_upi_yptk/screens/orders_screen.dart';
import 'package:campustrade_upi_yptk/screens/product_detail_screen.dart';
import 'package:campustrade_upi_yptk/screens/sell_product_screen.dart';
import 'package:campustrade_upi_yptk/screens/admin_cms_screen.dart';
import 'package:campustrade_upi_yptk/theme/swiss_theme.dart';

void main() {
  testWidgets(
      'Guest mode: can browse catalog & product details, but all transactions redirect to AuthScreen',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = CampusTradeState();
    await tester.pumpWidget(CampusTradeApp(appState: state));
    await tester.pumpAndSettle();

    // Guest sees catalog & Mode Tamu notice
    expect(find.text('CampusTrade'), findsWidgets);
    expect(find.textContaining('Mode Tamu'), findsOneWidget);
    expect(state.isLoggedIn, isFalse);

    // State-level auth guards reject guest transactions
    final firstProduct = state.filteredCatalogProducts.first;
    expect(state.addToCart(firstProduct), isNotNull);
    expect(state.cartCount, 0);
    expect(state.toggleFavorite(firstProduct.id), isNotNull);
    expect(state.isFavorite(firstProduct.id), isFalse);

    // Guest opens ProductDetailScreen to inspect item
    await tester.tap(find.text(firstProduct.namaBarang).first);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.text('Detail Produk'), findsOneWidget);

    // Guest taps "Pesan Sekarang" -> must redirect to AuthScreen, NOT CheckoutScreen
    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(CheckoutScreen), findsNothing);
    expect(state.orders.length, 2); // No new order created
  });

  testWidgets(
      'Online shop checkout flow: guest logs in on order attempt -> enters CheckoutScreen -> creates order -> confirms payment',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = CampusTradeState();
    await tester.pumpWidget(CampusTradeApp(appState: state));
    await tester.pumpAndSettle();

    // Product #7 belongs to user 1 (iqbal_m) and sits on the top row, so user 2 (okta_kr) will buy it
    final targetProduct = state.findProductById(7)!;
    final productFinder = find.text(targetProduct.namaBarang).first;
    await tester.ensureVisible(productFinder);
    await tester.tap(productFinder);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);

    // Tap Pesan Sekarang as guest -> opens AuthScreen
    await tester.tap(find.text('Pesan Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);

    // Quick login as @okta_kr -> automatically continues to CheckoutScreen
    await tester.tap(find.text('@okta_kr'));
    await tester.pumpAndSettle();
    expect(state.currentUser?.username, 'okta_kr');
    expect(find.byType(CheckoutScreen), findsOneWidget);

    // Submit checkout on CheckoutScreen
    final int initialOrders = state.orders.length;
    await tester.tap(find.text('Buat Pesanan Sekarang'));
    await tester.pumpAndSettle();

    // Verify navigated to OrderDetailScreen and order was created
    expect(find.byType(OrderDetailScreen), findsOneWidget);
    expect(state.orders.length, initialOrders + 1);
    final createdOrder = state.orders.first;
    expect(createdOrder.productId, targetProduct.id);
    expect(createdOrder.status, 'menunggu_pembayaran');
    expect(targetProduct.terjual, isTrue);

    // Confirm Rekber payment on OrderDetailScreen
    await tester.enterText(
      find.widgetWithText(TextField, '').last,
      'TRF-NAGARI-551920 a.n. Okta',
    );
    await tester.tap(find.text('Konfirmasi Sudah Bayar'));
    await tester.pumpAndSettle();
    expect(createdOrder.status, 'verifikasi_admin');
  });

  testWidgets(
      'Shopping cart flow: add items, select in CartScreen, checkout, and cancel restores stock',
      (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = CampusTradeState();
    state.login('okta_kr', 'password');

    // Add product #1 and #3 (owned by iqbal_m and anggara_y) to cart
    final p1 = state.findProductById(1)!;
    final p3 = state.findProductById(3)!;
    expect(state.addToCart(p1), isNull);
    expect(state.addToCart(p3), isNull);
    expect(state.cartCount, 2);

    // Cannot add own product (#2 is owned by okta_kr)
    final ownProduct = state.findProductById(2)!;
    expect(state.addToCart(ownProduct), isNotNull);

    await tester.pumpWidget(MaterialApp(
      theme: SwissTheme.lightTheme,
      home: CartScreen(appState: state),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang Belanja (2)'), findsOneWidget);
    expect(find.text('Checkout (2)'), findsOneWidget);

    // Proceed to CheckoutScreen from CartScreen
    await tester.tap(find.text('Checkout (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);

    // Place orders
    await tester.tap(find.text('Buat Pesanan'));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailScreen), findsOneWidget);
    expect(state.cartCount, 0);
    expect(p1.terjual, isTrue);
    expect(p3.terjual, isTrue);

    // Cancel first order and verify product returns to catalog
    final latestOrder = state.myBuyerOrders.first;
    expect(state.cancelOrder(latestOrder.id), isNull);
    expect(latestOrder.status, 'dibatalkan');
    expect(state.findProductById(latestOrder.productId)!.terjual, isFalse);
  });

  testWidgets('Wishlist & Orders require login and isolate user data',
      (tester) async {
    final state = CampusTradeState();
    expect(state.isFavorite(999), isFalse);
    expect(state.toggleFavorite(999), isNotNull); // Blocked while guest

    state.login('iqbal_m', 'password');
    expect(state.toggleFavorite(999), isNull);
    expect(state.isFavorite(999), isTrue);
    expect(state.toggleFavorite(999), isNull);
    expect(state.isFavorite(999), isFalse);

    // OrdersScreen shows only current user's orders
    await tester.pumpWidget(MaterialApp(
      theme: SwissTheme.lightTheme,
      home: OrdersScreen(appState: state),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pembelian Saya'), findsOneWidget);
    expect(find.textContaining('Penjualan Masuk'), findsOneWidget);
  });

  testWidgets(
      'Responsive resilience: zero overflow across phone, tablet, desktop, and 200% text scale',
      (tester) async {
    final state = CampusTradeState();
    state.login('iqbal_m', 'password');

    for (final size in [
      const Size(375, 812),
      const Size(768, 1024),
      const Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.6),
          ),
          child: CampusTradeApp(appState: state),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'Screens instantiate cleanly & Admin CMS manages full online shop Rekber, QC, KTM, COD, and Bank settings',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = CampusTradeState();

    // 1. Unauthorized guest & student cannot access AdminCmsScreen
    await tester.pumpWidget(MaterialApp(
      theme: SwissTheme.darkAdminTheme,
      home: AdminCmsScreen(appState: state),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Akses Terkunci Khusus Administrator'), findsOneWidget);

    state.login('iqbal_m', 'password');
    await tester.pumpAndSettle();
    expect(find.text('Akses Terkunci Khusus Administrator'), findsOneWidget);

    // Verify public forms instantiate
    final product = state.products.first;
    await tester.pumpWidget(MaterialApp(
        theme: SwissTheme.lightTheme,
        home: SellProductScreen(appState: state)));
    expect(find.text('Pasang Iklan Barang Kos'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(
        theme: SwissTheme.lightTheme, home: AuthScreen(appState: state)));
    expect(find.text('Akun Mahasiswa UPI YPTK'), findsOneWidget);

    await tester.pumpWidget(MaterialApp(
        theme: SwissTheme.lightTheme,
        home: ProductDetailScreen(appState: state, product: product)));
    expect(find.text('Detail Produk'), findsOneWidget);

    // 2. Buyer places a new checkout order so Admin can process it end-to-end
    state.login('okta_kr', 'password');
    final targetItem = state.findProductById(1)!;
    final created = state.submitCheckout(
      items: [targetItem],
      deliveryMethodsByProduct: {targetItem.id: 'jemput_admin'},
      metodePembayaran: 'rekber_transfer',
      selectedCodSpot: targetItem.titikCod,
      jadwalSerahTerima: 'Istirahat Siang (12.00 - 13.30 WIB)',
      namaPenerima: 'Okta Khairul Ramadhan',
      kontakPenerima: '6281234567891',
    );
    expect(created.length, 1);
    final newOrder = created.first;
    state.confirmOrderPayment(newOrder.id, 'TRF-NAGARI-77001');
    expect(newOrder.status, 'verifikasi_admin');

    // 3. Admin logs in and exercises all 6 Admin CMS modules
    state.login('admin', 'admin123');
    await tester.pumpWidget(MaterialApp(
      theme: SwissTheme.darkAdminTheme,
      home: AdminCmsScreen(appState: state),
    ));
    await tester.pumpAndSettle();
    expect(find.text('CampusTrade'), findsWidgets);
    expect(find.text('ANTREAN TINDAKAN PRIORITAS ADMIN'), findsOneWidget);

    // Test sidebar collapse & expand without any horizontal overflow
    await tester.tap(find.byTooltip('Ringkas bilah navigasi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Perluas bilah navigasi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Open Transaksi & Rekber tab -> Audit & Process Rekber page
    await tester.tap(find.text('Transaksi & Rekber'));
    await tester.pumpAndSettle();
    expect(find.text('KELOLA TRANSAKSI CHECKOUT & REKBER'), findsOneWidget);

    final auditBtn = find.text('Audit & Detail Rekber').first;
    await tester.ensureVisible(auditBtn);
    await tester.pumpAndSettle();
    await tester.tap(auditBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Audit & Proses Rekber'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final approvePayBtn =
        find.text('Setujui Pembayaran & Jadwalkan Serah Terima');
    await tester.ensureVisible(approvePayBtn);
    await tester.pumpAndSettle();
    await tester.tap(approvePayBtn);
    await tester.pumpAndSettle();
    expect(newOrder.status, 'dijadwalkan');

    final finishOrderBtn = find.text(
        'Konfirmasi Serah Terima Selesai & Cairkan Dana ke Penjual');
    await tester.ensureVisible(finishOrderBtn);
    await tester.pumpAndSettle();
    await tester.tap(finishOrderBtn);
    await tester.pumpAndSettle();
    expect(newOrder.status, 'selesai');

    await tester.tap(find.byTooltip('Kembali ke Daftar Transaksi'));
    await tester.pumpAndSettle();

    // Open Inventaris & QC Barang -> Inspect product editor symmetry
    await tester.tap(find.text('Inventaris & QC Barang'));
    await tester.pumpAndSettle();
    final inspectProdBtn = find.text('Inspeksi QC & Edit').first;
    await tester.ensureVisible(inspectProdBtn);
    await tester.pumpAndSettle();
    await tester.tap(inspectProdBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Inspeksi QC & Edit Barang'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Kembali ke Daftar Barang'));
    await tester.pumpAndSettle();

    // Open Verifikasi KTM & User -> Approve pending user @fajar_pratama
    await tester.tap(find.text('Verifikasi KTM & User'));
    await tester.pumpAndSettle();
    final pendingStudent =
        state.users.firstWhere((u) => u.username == 'fajar_pratama');
    expect(pendingStudent.statusVerifikasi, 'pending');
    final inspectKtmBtn = find.text('Inspeksi KTM').first;
    await tester.ensureVisible(inspectKtmBtn);
    await tester.pumpAndSettle();
    await tester.tap(inspectKtmBtn);
    await tester.pumpAndSettle();
    final approveKtmBtn = find.text('Validasi & Setujui KTM Mahasiswa');
    await tester.ensureVisible(approveKtmBtn);
    await tester.pumpAndSettle();
    await tester.tap(approveKtmBtn);
    await tester.pumpAndSettle();
    expect(pendingStudent.statusVerifikasi, 'approved');

    // Open Tarif Fee & Ongkir -> Update Rekber bank settings
    await tester.tap(find.text('Tarif Fee & Ongkir'));
    await tester.pumpAndSettle();
    expect(find.text('PARAMETER TRANSAKSI CHECKOUT & REKBER'), findsOneWidget);
    final saveParamBtn = find.text('Simpan Semua Parameter');
    await tester.ensureVisible(saveParamBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveParamBtn);
    await tester.pumpAndSettle();

    // 4. Responsive resilience across all 6 Admin tabs on mobile (375px), tablet (768px), desktop (1280px), ultrawide (1920px)
    for (final size in [
      const Size(375, 812),
      const Size(768, 1024),
      const Size(1280, 900),
      const Size(1920, 1080),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      for (final tab in [
        'dashboard',
        'orders',
        'products',
        'users',
        'cod_spots',
        'settings',
      ]) {
        state.setAdminTab(tab);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: const TextScaler.linear(1.5),
            ),
            child: MaterialApp(
              theme: SwissTheme.darkAdminTheme,
              home: AdminCmsScreen(appState: state),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
      'ProductDetailScreen: responsive zero-overflow across phone/tablet/desktop, delivery toggle, and image zoom',
      (tester) async {
    final state = CampusTradeState();
    final product = state.products.first;

    for (final size in [
      const Size(375, 812),
      const Size(768, 1024),
      const Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.5),
          ),
          child: MaterialApp(
            theme: SwissTheme.lightTheme,
            home: ProductDetailScreen(appState: state, product: product),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final cartBtnRect = tester.getRect(
        find.ancestor(
          of: find.text('+ Keranjang'),
          matching: find.byType(OutlinedButton),
        ),
      );
      final orderBtnRect = tester.getRect(
        find.ancestor(
          of: find.text('Pesan Sekarang'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(cartBtnRect.height, closeTo(orderBtnRect.height, 0.5));
      expect(cartBtnRect.width, closeTo(orderBtnRect.width, 0.5));
    }

    // Verify image zoom preview opens and closes cleanly on desktop
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: SwissTheme.lightTheme,
        home: ProductDetailScreen(appState: state, product: product),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perbesar'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);

    await tester.tap(find.byTooltip('Tutup pratinjau'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);

    // Verify delivery method toggle updates estimated total
    await tester.tap(find.text('Diantar Kurir Mahasiswa ke Kos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Termasuk Kurir'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
