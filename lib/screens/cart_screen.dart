import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

/// ============================================================================
/// CART SCREEN (KERANJANG BELANJA ONLINE SHOP CAMPUSTRADE)
/// ============================================================================
class CartScreen extends StatefulWidget {
  final CampusTradeState appState;

  const CartScreen({
    super.key,
    required this.appState,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    super.dispose();
  }

  Future<void> _openAuthScreen() async {
    await Navigator.of(context).push<bool>(
      SwissPageRoute(
        builder: (_) => AuthScreen(
          appState: widget.appState,
          redirectReason:
              'Masuk akun mahasiswa terlebih dahulu untuk mengakses keranjang belanja dan melanjutkan checkout.',
        ),
      ),
    );
  }

  void _proceedToCheckout() {
    final List<ProductModel> selected = widget.appState.selectedCartProducts;
    final String? err = widget.appState.validateCheckoutAccess(selected);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(err),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      SwissPageRoute(
        builder: (_) => CheckoutScreen(
          appState: widget.appState,
          items: selected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final bool isTablet = screenWidth >= 640 && screenWidth < 960;
    final bool isLoggedIn = widget.appState.isLoggedIn;
    final List<CartItemModel> cartItems = widget.appState.cartItems;
    final List<ProductModel> selectedProducts =
        widget.appState.selectedCartProducts;

    final int subtotalBarang =
        selectedProducts.fold(0, (sum, p) => sum + p.harga);
    final int subtotalFee =
        selectedProducts.fold(0, (sum, p) => sum + p.biayaVerifikasi);
    final int estimasiTotalAwal = subtotalBarang + subtotalFee;

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          tooltip: 'Kembali ke Katalog',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isLoggedIn
              ? 'Keranjang Belanja (${cartItems.length})'
              : 'Keranjang Belanja',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
      ),
      bottomNavigationBar: (!isLoggedIn || cartItems.isEmpty || isDesktop)
          ? null
          : _buildMobileCheckoutBar(
              selectedProducts.length,
              estimasiTotalAwal,
            ),
      body: SafeArea(
        top: false,
        child: !isLoggedIn
            ? _buildAuthLockedState()
            : cartItems.isEmpty
                ? _buildEmptyCartState()
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop || isTablet ? 24 : 16,
                      vertical: 18,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: isDesktop
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _buildCartItemsColumn(cartItems),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    flex: 2,
                                    child: _buildDesktopSummaryCard(
                                      selectedProducts,
                                      subtotalBarang,
                                      subtotalFee,
                                      estimasiTotalAwal,
                                    ),
                                  ),
                                ],
                              )
                            : _buildCartItemsColumn(cartItems),
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildAuthLockedState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: SwissColors.canvasPure,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SwissColors.borderHairline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: SwissColors.rauschCoral.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 28,
                    color: SwissColors.rauschCoral,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Masuk Akun untuk Membuka Keranjang',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 17, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pengunjung tanpa akun hanya dapat meninjau katalog barang. Masuk dengan akun mahasiswa untuk menyimpan keranjang dan melakukan checkout.',
                  textAlign: TextAlign.center,
                  style: SwissTheme.sans(
                    size: 12,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _openAuthScreen,
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Masuk atau Daftar Akun'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCartState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: SwissColors.canvasPure,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SwissColors.borderHairline),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    size: 30,
                    color: SwissColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Keranjang Belanja Masih Kosong',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pilih perabotan, elektronik, atau buku kuliah dari katalog lalu tekan tombol "+ Keranjang" untuk menggabungkan pesanan.',
                  textAlign: TextAlign.center,
                  style: SwissTheme.sans(
                    size: 12,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.storefront_outlined, size: 18),
                    label: const Text('Cari Barang di Katalog'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemsColumn(List<CartItemModel> cartItems) {
    final bool allSelected =
        cartItems.isNotEmpty && cartItems.every((c) => c.isSelected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Select All Control Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: SwissColors.canvasPure,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: SwissColors.borderHairline),
          ),
          child: Row(
            children: [
              Checkbox(
                value: allSelected,
                activeColor: SwissColors.rauschCoral,
                onChanged: (val) {
                  widget.appState.setAllCartItemsSelection(val ?? false);
                },
              ),
              Expanded(
                child: Text(
                  'Pilih Semua Barang (${cartItems.length} unit)',
                  style: SwissTheme.display(size: 13, weight: FontWeight.w700),
                ),
              ),
              AnimatedSwitcher(
                duration: SwissMotion.duration(context, SwissMotion.fast),
                switchInCurve: SwissMotion.curveOut,
                child: cartItems.any((c) => c.isSelected)
                    ? TextButton.icon(
                        key: const ValueKey<String>('remove_selected_btn'),
                        onPressed: () {
                          final ids = cartItems
                              .where((c) => c.isSelected)
                              .map((c) => c.productId)
                              .toList();
                          for (final id in ids) {
                            widget.appState.removeFromCart(id);
                          }
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: SwissColors.dangerRose,
                        ),
                        label: Text(
                          'Hapus Terpilih',
                          style: SwissTheme.sans(
                            size: 11,
                            weight: FontWeight.w700,
                            color: SwissColors.dangerRose,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(
                        key: ValueKey<String>('remove_selected_empty'),
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Individual Cart Cards
        ...cartItems.asMap().entries.map((entry) {
          final int index = entry.key;
          final CartItemModel item = entry.value;
          final ProductModel? product =
              widget.appState.findProductById(item.productId);
          if (product == null) return const SizedBox.shrink();
          return SwissStaggeredItem(
            key: ValueKey<int>(item.productId),
            index: index,
            child: _buildCartItemCard(item, product),
          );
        }),
      ],
    );
  }

  Widget _buildCartItemCard(CartItemModel item, ProductModel p) {
    return AnimatedContainer(
      duration: SwissMotion.duration(context, SwissMotion.fast),
      curve: SwissMotion.curveOut,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: item.isSelected
            ? SwissColors.canvasPure
            : SwissColors.canvasPure.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isSelected
              ? SwissColors.rauschCoral.withValues(alpha: 0.55)
              : SwissColors.borderHairline,
          width: item.isSelected ? 1.5 : 1.0,
        ),
        boxShadow: item.isSelected
            ? [
                BoxShadow(
                  color: SwissColors.rauschCoral.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Seller Header
          Row(
            children: [
              Checkbox(
                value: item.isSelected,
                activeColor: SwissColors.rauschCoral,
                onChanged: (_) =>
                    widget.appState.toggleCartItemSelection(p.id),
              ),
              const Icon(
                Icons.person_pin_circle_outlined,
                size: 15,
                color: SwissColors.verifiedEmerald,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${p.namaPenjual} • ${p.lokasiKos}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.sans(
                    size: 11,
                    weight: FontWeight.w700,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus ${p.namaBarang} dari keranjang',
                icon: const Icon(
                  Icons.delete_outline,
                  size: 19,
                  color: SwissColors.inkSecondary,
                ),
                onPressed: () {
                  widget.appState.removeFromCart(p.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          '"${p.namaBarang}" dihapus dari keranjang belanja.'),
                    ),
                  );
                },
              ),
            ],
          ),
          const Divider(height: 12, color: SwissColors.borderHairline),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              Navigator.of(context).push(
                SwissPageRoute(
                  builder: (_) => ProductDetailScreen(
                    appState: widget.appState,
                    product: p,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductImageBox(
                    imageUrl: p.foto,
                    productName: p.namaBarang,
                    category: p.kategori,
                    width: 78,
                    height: 78,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.namaBarang,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: SwissTheme.display(
                            size: 13.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Titik COD: ${p.titikCod} (${p.distanceToCampusKm} km)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SwissTheme.sans(
                            size: 11,
                            color: SwissColors.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _buildSmallTag(
                              p.allowsCourier
                                  ? 'Bisa COD / Kurir Kos'
                                  : 'Khusus COD Kampus',
                              SwissColors.escrowIndigo,
                            ),
                            _buildSmallTag(
                              '1 Unit Tersedia',
                              SwissColors.verifiedEmerald,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              SwissTheme.formatRupiah(p.harga),
                              style: SwissTheme.display(
                                size: 15,
                                weight: FontWeight.w900,
                                color: SwissColors.rauschCoral,
                              ),
                            ),
                            Text(
                              '+Rekber ${SwissTheme.formatRupiah(p.biayaVerifikasi)}',
                              style: SwissTheme.mono(
                                size: 10,
                                color: SwissColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmallTag(String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: SwissTheme.mono(
          size: 9.5,
          weight: FontWeight.w700,
          color: accent,
        ),
      ),
    );
  }

  Widget _buildDesktopSummaryCard(
    List<ProductModel> selected,
    int subtotalBarang,
    int subtotalFee,
    int estimasiTotal,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RINGKASAN BELANJA',
            style: SwissTheme.mono(
              size: 10.5,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          _buildSummaryRow(
            'Total Harga (${selected.length} barang)',
            SwissTheme.formatRupiah(subtotalBarang),
          ),
          const SizedBox(height: 6),
          _buildSummaryRow(
            'Biaya Verifikasi QC & Rekber',
            SwissTheme.formatRupiah(subtotalFee),
          ),
          const SizedBox(height: 6),
          _buildSummaryRow(
            'Ongkos Kirim',
            'Dihitung di Checkout',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: SwissColors.borderHairline),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Estimasi Tagihan',
                style: SwissTheme.display(size: 14, weight: FontWeight.w800),
              ),
              SwissAnimatedRupiah(
                amount: estimasiTotal,
                style: SwissTheme.display(
                  size: 17,
                  weight: FontWeight.w900,
                  color: SwissColors.rauschCoral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwissPressScale(
            child: ElevatedButton.icon(
              onPressed: selected.isEmpty ? null : _proceedToCheckout,
              icon: const Icon(Icons.lock_outline, size: 17),
              label: Text('Lanjut ke Checkout (${selected.length})'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: SwissTheme.sans(size: 12, color: SwissColors.inkSecondary),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: SwissTheme.mono(
            size: 11.5,
            weight: FontWeight.w700,
            color: SwissColors.inkPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCheckoutBar(int selectedCount, int estimasiTotal) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: SwissColors.canvasPure,
        border: Border(top: BorderSide(color: SwissColors.borderHairline)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subtotal ($selectedCount barang)',
                    style: SwissTheme.sans(
                      size: 11,
                      color: SwissColors.inkSecondary,
                    ),
                  ),
                  SwissAnimatedRupiah(
                    amount: estimasiTotal,
                    style: SwissTheme.display(
                      size: 16,
                      weight: FontWeight.w900,
                      color: SwissColors.rauschCoral,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SwissPressScale(
              child: ElevatedButton.icon(
                onPressed: selectedCount == 0 ? null : _proceedToCheckout,
                icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                label: Text('Checkout ($selectedCount)'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
