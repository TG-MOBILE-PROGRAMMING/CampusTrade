import 'package:flutter/material.dart';
import '../models/models.dart';
import '../screens/auth_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/sell_product_screen.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';

/// ============================================================================
/// NATIVE PAGE NAVIGATION HELPERS
/// ============================================================================

void showProductDetailModal(
  BuildContext context,
  CampusTradeState appState,
  ProductModel product,
) {
  Navigator.of(context).push(
    SwissPageRoute(
      builder: (_) => ProductDetailScreen(appState: appState, product: product),
    ),
  );
}

void showSellProductModal(BuildContext context, CampusTradeState appState) {
  if (!appState.isLoggedIn) {
    Navigator.of(context).push(
      SwissPageRoute(
        style: SwissRouteStyle.slideUp,
        builder: (_) => AuthScreen(
          appState: appState,
          redirectReason:
              'Masuk akun mahasiswa terverifikasi untuk memasang iklan barang.',
        ),
      ),
    );
    return;
  }
  Navigator.of(context).push(
    SwissPageRoute(
      style: SwissRouteStyle.slideUp,
      builder: (_) => SellProductScreen(appState: appState),
    ),
  );
}

void showAuthModal(
  BuildContext context,
  CampusTradeState appState, {
  String initialTab = 'login',
  String? redirectReason,
}) {
  Navigator.of(context).push(
    SwissPageRoute(
      style: SwissRouteStyle.slideUp,
      builder: (_) => AuthScreen(
        appState: appState,
        initialTab: initialTab,
        redirectReason: redirectReason,
      ),
    ),
  );
}

void openCartScreen(BuildContext context, CampusTradeState appState) {
  if (!appState.isLoggedIn) {
    showAuthModal(
      context,
      appState,
      redirectReason:
          'Masuk akun terlebih dahulu untuk mengakses Keranjang Belanja.',
    );
    return;
  }
  Navigator.of(context).push(
    SwissPageRoute(
      builder: (_) => CartScreen(appState: appState),
    ),
  );
}

void openCheckoutScreen(
  BuildContext context,
  CampusTradeState appState,
  List<ProductModel> items, {
  String? initialDeliveryMethod,
}) {
  if (!appState.isLoggedIn) {
    showAuthModal(
      context,
      appState,
      redirectReason:
          'Masuk akun terlebih dahulu untuk memesan barang di halaman Checkout.',
    );
    return;
  }
  Navigator.of(context).push(
    SwissPageRoute(
      builder: (_) => CheckoutScreen(
        appState: appState,
        items: items,
        initialDeliveryMethod: initialDeliveryMethod,
      ),
    ),
  );
}
