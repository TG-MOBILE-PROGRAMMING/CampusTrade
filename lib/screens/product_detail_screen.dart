import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';
import '../widgets/geospatial_map_widget.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'cart_screen.dart';
import 'chat_room_screen.dart';
import 'checkout_screen.dart';

/// ============================================================================
/// PRODUCT DETAIL SCREEN (RINCIAN PRODUK, KERANJANG, & LANJUT KE CHECKOUT)
/// ============================================================================
/// Pengunjung yang belum login dapat membaca seluruh spesifikasi, foto, rute COD,
/// dan simulasi biaya barang, namun tombol transaksi (+ Keranjang, Pesan Sekarang,
/// Wishlist, Chat Penjual) mewajibkan login terlebih dahulu.
class ProductDetailScreen extends StatefulWidget {
  final CampusTradeState appState;
  final ProductModel product;

  const ProductDetailScreen({
    super.key,
    required this.appState,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String _deliveryMethod; // 'jemput_admin' or 'antar_admin'

  @override
  void initState() {
    super.initState();
    _deliveryMethod =
        widget.product.allowsPickup ? 'jemput_admin' : 'antar_admin';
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

  int get _ongkir {
    if (_deliveryMethod != 'antar_admin') return 0;
    return widget.product.biayaOngkir > 0
        ? widget.product.biayaOngkir
        : widget.appState.calculateShippingFee(
            widget.product.kategori,
            widget.product.distanceToCampusKm,
          );
  }

  int get _total =>
      widget.product.harga + widget.product.biayaVerifikasi + _ongkir;

  Future<bool> _ensureAuthenticated(String reason) async {
    if (widget.appState.isLoggedIn) return true;

    final bool? loggedIn = await Navigator.of(context).push<bool>(
      SwissPageRoute(
        builder: (_) => AuthScreen(
          appState: widget.appState,
          redirectReason: reason,
          stayOnCatalogForAdmin: true,
        ),
      ),
    );
    return loggedIn == true && widget.appState.isLoggedIn;
  }

  Future<void> _handleToggleFavorite() async {
    final bool ok = await _ensureAuthenticated(
      'Masuk akun terlebih dahulu untuk menyimpan barang ke Wishlist.',
    );
    if (!ok || !mounted) return;
    widget.appState.toggleFavorite(widget.product.id);
    final bool nowFav = widget.appState.isFavorite(widget.product.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nowFav
              ? 'Barang disimpan ke Wishlist Anda.'
              : 'Barang dihapus dari Wishlist.',
        ),
      ),
    );
  }

  Future<void> _handleOpenCart() async {
    final bool ok = await _ensureAuthenticated(
      'Masuk akun terlebih dahulu untuk membuka Keranjang Belanja.',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      SwissPageRoute(
        builder: (_) => CartScreen(appState: widget.appState),
      ),
    );
  }

  Future<void> _handleAddToCart() async {
    final ProductModel p = widget.product;
    final bool ok = await _ensureAuthenticated(
      'Masuk akun terlebih dahulu untuk menambahkan "${p.namaBarang}" ke keranjang.',
    );
    if (!ok || !mounted) return;

    if (widget.appState.isInCart(p.id)) {
      Navigator.of(context).push(
        SwissPageRoute(
          builder: (_) => CartScreen(appState: widget.appState),
        ),
      );
      return;
    }

    final String? err = widget.appState.addToCart(p);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(err),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: SwissColors.verifiedEmerald,
        content: Text('"${p.namaBarang}" ditambahkan ke Keranjang Belanja.'),
        action: SnackBarAction(
          label: 'LIHAT',
          textColor: Colors.white,
          onPressed: () {
            Navigator.of(context).push(
              SwissPageRoute(
                builder: (_) => CartScreen(appState: widget.appState),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleBuyNowCheckout() async {
    final ProductModel p = widget.product;
    final bool ok = await _ensureAuthenticated(
      'Masuk akun terlebih dahulu untuk memesan "${p.namaBarang}" di halaman Checkout.',
    );
    if (!ok || !mounted) return;

    final String? err = widget.appState.validateCheckoutAccess([p]);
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
          items: [p],
          initialDeliveryMethod: _deliveryMethod,
        ),
      ),
    );
  }

  Future<void> _handleChatSeller() async {
    final ProductModel p = widget.product;
    final bool ok = await _ensureAuthenticated(
      'Masuk akun terlebih dahulu untuk mulai chat in-app dengan penjual.',
    );
    if (!ok || !mounted) return;

    final String? err = widget.appState.validateProductChat(p);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(err),
        ),
      );
      return;
    }

    final ChatThreadModel? thread =
        widget.appState.openOrCreateProductChat(p);
    if (thread == null || !mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          appState: widget.appState,
          threadId: thread.id,
        ),
      ),
    );
  }

  void _shareProduct() {
    final String shareText =
        'CampusTrade UPI YPTK: ${widget.product.namaBarang} (${SwissTheme.formatRupiah(widget.product.harga)}) di ${widget.product.lokasiKos}. Titik COD: ${widget.product.titikCod}.';
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Informasi produk berhasil disalin ke Clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openImagePreview(ProductModel p) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.86),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820, maxHeight: 680),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.namaBarang,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwissTheme.display(
                          size: 14,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      tooltip: 'Tutup pratinjau',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.14),
                      ),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      color: SwissColors.inkPrimary,
                      child: InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 4.0,
                        child: ProductImageBox(
                          imageUrl: p.foto,
                          productName: p.namaBarang,
                          category: p.kategori,
                          width: double.infinity,
                          height: 480,
                          iconSize: 56,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Cubit atau gulir untuk memperbesar foto kondisi barang',
                  style: SwissTheme.sans(
                    size: 11.5,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isDesktop = screenWidth >= 960;
    final ProductModel p = widget.product;
    final bool isFav = widget.appState.isFavorite(p.id);
    final int cartCount = widget.appState.cartCount;
    final UserModel? currentUser = widget.appState.currentUser;
    final bool isOwnProduct =
        currentUser != null && p.userId != null && currentUser.id == p.userId;

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: SwissColors.borderHairline,
          ),
        ),
        title: Text(
          'Detail Produk',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: SwissAnimatedHeartIcon(
              isFavorite: isFav,
              size: 22,
            ),
            tooltip: isFav ? 'Hapus dari Wishlist' : 'Simpan ke Wishlist',
            onPressed: _handleToggleFavorite,
          ),
          IconButton(
            icon: SwissAnimatedBadge(
              count: cartCount,
              backgroundColor: SwissColors.rauschCoral,
              child: const Icon(
                Icons.shopping_cart_outlined,
                color: SwissColors.inkPrimary,
              ),
            ),
            tooltip: 'Keranjang Belanja',
            onPressed: _handleOpenCart,
          ),
          IconButton(
            icon: const Icon(
              Icons.share_outlined,
              color: SwissColors.inkPrimary,
            ),
            tooltip: 'Bagikan Produk',
            onPressed: _shareProduct,
          ),
          const SizedBox(width: 6),
        ],
      ),
      bottomNavigationBar: _buildStickyBottomBar(p, isOwnProduct, screenWidth),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 28 : 16,
            vertical: isDesktop ? 24 : 16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!widget.appState.isLoggedIn) ...[
                    _buildGuestNoticeBanner(),
                    const SizedBox(height: 16),
                  ],
                  if (!p.isAvailable) ...[
                    _buildUnavailableBanner(p),
                    const SizedBox(height: 16),
                  ],
                  isDesktop
                      ? _buildDesktopLayout(p)
                      : _buildMobileLayout(p, screenWidth),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestNoticeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: SwissColors.amber50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.amber300),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: SwissColors.cautionAmber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Mode Tamu: Masuk akun mahasiswa untuk menambah ke keranjang atau lanjut ke Checkout.',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: SwissColors.amber900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _ensureAuthenticated(
              'Masuk akun mahasiswa UPI YPTK untuk mulai bertransaksi di CampusTrade.',
            ),
            style: TextButton.styleFrom(
              foregroundColor: SwissColors.amber900,
              backgroundColor: SwissColors.amber100,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: const Size(44, 34),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Masuk',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w700,
                color: SwissColors.amber900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnavailableBanner(ProductModel p) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: SwissColors.rose50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.rose200),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: SwissColors.dangerRose,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              p.terjual
                  ? 'Unit ini sedang dalam proses pesanan aktif atau sudah terjual.'
                  : 'Unit ini sedang dalam peninjauan kurasi QC Admin (${p.statusVerifikasi.toUpperCase()}).',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w700,
                color: SwissColors.dangerRose,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(ProductModel p, double screenWidth) {
    final double heroHeight = screenWidth >= 600 ? 340 : 272;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildImageHero(p, height: heroHeight),
        const SizedBox(height: 16),
        _buildPriceAndTitle(p, isDesktop: false),
        const SizedBox(height: 16),
        _buildDeliveryPreviewSelector(p),
        const SizedBox(height: 16),
        _buildSpecificationsCard(p),
        const SizedBox(height: 16),
        _buildDescriptionCard(p),
        const SizedBox(height: 16),
        _buildSellerCard(p),
        const SizedBox(height: 16),
        _buildRouteMapSection(p),
        const SizedBox(height: 16),
        _buildEscrowTrustCard(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildDesktopLayout(ProductModel p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImageHero(p, height: 420),
              const SizedBox(height: 20),
              _buildSpecificationsCard(p),
              const SizedBox(height: 16),
              _buildDescriptionCard(p),
              const SizedBox(height: 16),
              _buildRouteMapSection(p),
              const SizedBox(height: 16),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          flex: 9,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPriceAndTitle(p, isDesktop: true),
              const SizedBox(height: 16),
              _buildDeliveryPreviewSelector(p),
              const SizedBox(height: 16),
              _buildSellerCard(p),
              const SizedBox(height: 16),
              _buildEscrowTrustCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageHero(ProductModel p, {required double height}) {
    return Material(
      color: SwissColors.canvasPure,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openImagePreview(p),
        child: Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SwissColors.borderHairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: SwissMotion.productHeroTag(p.id),
                child: ProductImageBox(
                  imageUrl: p.foto,
                  productName: p.namaBarang,
                  category: p.kategori,
                  height: height,
                  iconSize: 48,
                ),
              ),
              if (p.terjual)
                Container(
                  color: Colors.black.withValues(alpha: 0.42),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: SwissColors.inkPrimary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      'UNIT TERPESAN',
                      style: SwissTheme.mono(
                        size: 12,
                        weight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: SwissColors.inkPrimary.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 13,
                        color: SwissColors.emerald400,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        p.statusVerifikasi == 'approved'
                            ? 'LOLOS KURASI QC'
                            : p.statusVerifikasi.toUpperCase(),
                        style: SwissTheme.mono(
                          size: 10,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: SwissColors.canvasPure.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: SwissColors.borderHairline),
                  ),
                  child: Text(
                    p.terjual ? 'TERPESAN' : 'STOK 1 UNIT',
                    style: SwissTheme.mono(
                      size: 10,
                      weight: FontWeight.w700,
                      color: p.terjual
                          ? SwissColors.dangerRose
                          : SwissColors.verifiedEmerald,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: SwissColors.inkPrimary.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.zoom_in,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Perbesar',
                        style: SwissTheme.sans(
                          size: 11,
                          weight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceAndTitle(ProductModel p, {required bool isDesktop}) {
    final int savedAmount =
        p.effectiveOriginalPrice > p.harga ? p.effectiveOriginalPrice - p.harga : 0;
    final String deliveryShort = p.metodePengiriman == 'semua'
        ? 'COD / Kurir'
        : (p.metodePengiriman == 'jemput_mandiri' ? 'COD Kampus' : 'Kurir Kos');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 22 : 18),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: SwissColors.zinc100,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  p.kategori,
                  style: SwissTheme.sans(
                    size: 11,
                    weight: FontWeight.w700,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: SwissColors.emerald50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: SwissColors.verifiedEmerald,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        '${p.distanceToCampusKm} km dari UPI YPTK',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwissTheme.sans(
                          size: 11,
                          weight: FontWeight.w700,
                          color: SwissColors.verifiedEmerald,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p.namaBarang,
            style: SwissTheme.display(
              size: isDesktop ? 22 : 20,
              weight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                SwissTheme.formatRupiah(p.harga),
                style: SwissTheme.display(
                  size: isDesktop ? 28 : 25,
                  weight: FontWeight.w900,
                  color: SwissColors.rauschCoral,
                  letterSpacing: -0.5,
                ),
              ),
              if (p.savingsPercent > 0) ...[
                Text(
                  SwissTheme.formatRupiah(p.effectiveOriginalPrice),
                  style: SwissTheme.sans(
                    size: 13.5,
                    color: SwissColors.inkMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: SwissColors.rose100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Hemat ${p.savingsPercent}%',
                    style: SwissTheme.mono(
                      size: 10.5,
                      weight: FontWeight.w700,
                      color: SwissColors.dangerRose,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (savedAmount > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Lebih hemat ${SwissTheme.formatRupiah(savedAmount)} dibanding estimasi harga baru',
              style: SwissTheme.sans(
                size: 11.5,
                color: SwissColors.inkMuted,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SwissColors.canvasWarm,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SwissColors.borderHairline),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double textScale =
                    MediaQuery.textScalerOf(context).scale(1.0);
                final bool stacked = constraints.maxWidth / textScale < 340;
                final List<Widget> highlights = [
                  _buildQuickHighlightItem(
                    icon: Icons.verified_outlined,
                    iconColor: SwissColors.verifiedEmerald,
                    label: 'Kondisi',
                    value: p.kondisi,
                  ),
                  _buildQuickHighlightItem(
                    icon: Icons.handshake_outlined,
                    iconColor: SwissColors.escrowIndigo,
                    label: 'Titik COD',
                    value: p.titikCod,
                  ),
                  _buildQuickHighlightItem(
                    icon: Icons.local_shipping_outlined,
                    iconColor: SwissColors.inkPrimary,
                    label: 'Serah Terima',
                    value: deliveryShort,
                  ),
                ];

                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      highlights[0],
                      const Divider(height: 16, color: SwissColors.borderHairline),
                      highlights[1],
                      const Divider(height: 16, color: SwissColors.borderHairline),
                      highlights[2],
                    ],
                  );
                }

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: highlights[0]),
                      const VerticalDivider(
                        width: 18,
                        thickness: 1,
                        color: SwissColors.borderHairline,
                      ),
                      Expanded(child: highlights[1]),
                      const VerticalDivider(
                        width: 18,
                        thickness: 1,
                        color: SwissColors.borderHairline,
                      ),
                      Expanded(child: highlights[2]),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickHighlightItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SwissTheme.sans(
                  size: 10.5,
                  weight: FontWeight.w600,
                  color: SwissColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: SwissTheme.sans(
            size: 12,
            weight: FontWeight.w700,
            color: SwissColors.inkPrimary,
            height: 1.25,
          ),
        ),
      ],
    );
  }

  Widget _buildRouteMapSection(ProductModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_outlined,
                size: 15,
                color: SwissColors.inkMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'PETA RUTE KOS KE TITIK COD',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.inkMuted,
                  ),
                ),
              ),
              Text(
                '${p.distanceToCampusKm} km',
                style: SwissTheme.mono(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: SwissColors.verifiedEmerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DetailRouteMiniMap(product: p),
        ],
      ),
    );
  }

  Widget _buildSellerCard(ProductModel p) {
    final String initials = p.namaPenjual.trim().isNotEmpty
        ? p.namaPenjual
            .trim()
            .split(RegExp(r'\s+'))
            .take(2)
            .map((w) => w[0])
            .join()
            .toUpperCase()
        : 'CT';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'IDENTITAS PENJUAL MAHASISWA',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.inkMuted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: SwissColors.emerald50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'KTM TERVERIFIKASI',
                  style: SwissTheme.mono(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: SwissColors.verifiedEmerald,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: SwissColors.indigo100,
                child: Text(
                  initials,
                  style: SwissTheme.mono(
                    size: 13.5,
                    weight: FontWeight.w800,
                    color: SwissColors.escrowIndigo,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.namaPenjual,
                            style: SwissTheme.display(
                              size: 14.5,
                              weight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified,
                          size: 15,
                          color: SwissColors.verifiedEmerald,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.jurusanPenjual} • NIM ${p.nimPenjual}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.home_outlined,
                          size: 13,
                          color: SwissColors.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            p.lokasiKos,
                            style: SwissTheme.sans(
                              size: 11.5,
                              color: SwissColors.inkPrimary,
                              weight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEscrowTrustCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.escrowBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.escrowBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: const BoxDecoration(
              color: SwissColors.emerald100,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_outlined,
              color: SwissColors.verifiedEmerald,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jaminan Rekber & Inspeksi Fisik CampusTrade',
                  style: SwissTheme.display(size: 13, weight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pembayaran Anda ditahan di rekening perantara CampusTrade hingga kondisi fisik barang dicocokkan dengan catatan QC dan diterima di titik COD atau alamat kos tujuan.',
                  style: SwissTheme.sans(
                    size: 11.5,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecificationsCard(ProductModel p) {
    final String deliveryLabel = p.metodePengiriman == 'semua'
        ? 'Bisa Jemput COD Kampus / Diantar Kurir Kos'
        : (p.metodePengiriman == 'jemput_mandiri'
            ? 'Khusus Jemput Mandiri di Titik COD Kampus'
            : 'Khusus Diantar Kurir ke Kos');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SPESIFIKASI & LAPORAN QC FISIK',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SwissColors.emerald50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SwissColors.emerald200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: SwissColors.verifiedEmerald,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catatan Kurasi QC Admin',
                        style: SwissTheme.sans(
                          size: 11,
                          weight: FontWeight.w700,
                          color: SwissColors.emerald800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        p.catatanQcAdmin,
                        style: SwissTheme.sans(
                          size: 12,
                          weight: FontWeight.w600,
                          height: 1.4,
                          color: SwissColors.emerald900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildSpecRow('Kondisi Fisik', p.kondisi),
          _buildSpecRow('Kategori', p.kategori),
          _buildSpecRow('Lokasi Kos Asal', p.lokasiKos),
          _buildSpecRow('Titik COD Utama', p.titikCod),
          _buildSpecRow('Opsi Penyerahan', deliveryLabel, isLast: true),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: EdgeInsets.only(top: 9, bottom: isLast ? 0 : 9),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: SwissColors.borderHairline),
              ),
            ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
          if (constraints.maxWidth / textScale < 280) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: SwissTheme.sans(
                    size: 11,
                    color: SwissColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: SwissTheme.sans(
                    size: 12,
                    weight: FontWeight.w600,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  label,
                  style: SwissTheme.sans(
                    size: 11.5,
                    color: SwissColors.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 6,
                child: Text(
                  value,
                  style: SwissTheme.sans(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDescriptionCard(ProductModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DESKRIPSI PENJUAL',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            p.deskripsi.trim().isNotEmpty
                ? p.deskripsi
                : 'Penjual belum menambahkan catatan tambahan. Kondisi barang mengacu pada laporan QC fisik di atas.',
            style: SwissTheme.sans(
              size: 13,
              height: 1.55,
              color: SwissColors.inkPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryPreviewSelector(ProductModel p) {
    final int estCourierFee = p.biayaOngkir > 0
        ? p.biayaOngkir
        : widget.appState.calculateShippingFee(
            p.kategori,
            p.distanceToCampusKm,
          );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SIMULASI PENGIRIMAN SEBELUM CHECKOUT',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          if (p.allowsPickup)
            _buildDeliveryOptionTile(
              selected: _deliveryMethod == 'jemput_admin',
              onTap: () => setState(() => _deliveryMethod = 'jemput_admin'),
              title: 'Jemput Mandiri di Kampus (COD Gratis)',
              subtitle:
                  'Titik temu: ${p.titikCod} (bisa disesuaikan di Checkout)',
              trailingText: 'GRATIS',
              trailingColor: SwissColors.verifiedEmerald,
            ),
          if (p.allowsPickup && p.allowsCourier) const SizedBox(height: 10),
          if (p.allowsCourier)
            _buildDeliveryOptionTile(
              selected: _deliveryMethod == 'antar_admin',
              onTap: () => setState(() => _deliveryMethod = 'antar_admin'),
              title: 'Diantar Kurir Mahasiswa ke Kos',
              subtitle: 'Alamat lengkap kos diisi saat masuk halaman Checkout',
              trailingText: SwissTheme.formatRupiah(estCourierFee),
              trailingColor: SwissColors.inkPrimary,
            ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SwissColors.escrowBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SwissColors.borderHairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildPriceSummaryRow(
                  'Harga Barang',
                  SwissTheme.formatRupiah(p.harga),
                ),
                _buildPriceSummaryRow(
                  'Biaya Verifikasi Fisik & Rekber',
                  SwissTheme.formatRupiah(p.biayaVerifikasi),
                ),
                _buildPriceSummaryRow(
                  'Estimasi Ongkir',
                  _ongkir == 0
                      ? 'Rp 0 (COD Kampus)'
                      : SwissTheme.formatRupiah(_ongkir),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(
                    height: 1,
                    color: SwissColors.borderHairline,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Estimasi Total Checkout',
                        style: SwissTheme.display(
                          size: 13,
                          weight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SwissAnimatedRupiah(
                      amount: _total,
                      style: SwissTheme.display(
                        size: 16.5,
                        weight: FontWeight.w900,
                        color: SwissColors.rauschCoral,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryOptionTile({
    required bool selected,
    required VoidCallback onTap,
    required String title,
    required String subtitle,
    required String trailingText,
    required Color trailingColor,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: SwissMotion.duration(context, SwissMotion.fast),
          curve: SwissMotion.curveOut,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? SwissColors.emerald50 : SwissColors.canvasPure,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? SwissColors.verifiedEmerald
                  : SwissColors.controlBorder,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: selected
                    ? SwissColors.verifiedEmerald
                    : SwissColors.inkSecondary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SwissTheme.display(
                        size: 12.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: SwissTheme.sans(
                        size: 11,
                        height: 1.35,
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                trailingText,
                style: SwissTheme.mono(
                  size: 11,
                  weight: FontWeight.w700,
                  color: trailingColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriceSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: SwissTheme.sans(
                size: 11.5,
                color: SwissColors.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: SwissTheme.mono(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: SwissColors.inkPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar(
    ProductModel p,
    bool isOwnProduct,
    double screenWidth,
  ) {
    final bool inCart = widget.appState.isInCart(p.id);
    final bool available = p.isAvailable;
    final bool isWideBar = screenWidth >= 840;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWideBar ? 24 : 16,
        vertical: 12,
      ),
      decoration: const BoxDecoration(
        color: SwissColors.canvasPure,
        border: Border(top: BorderSide(color: SwissColors.borderHairline)),
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: isOwnProduct
                ? Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 18,
                        color: SwissColors.inkSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Ini adalah iklan barang milik Anda sendiri.',
                          style: SwissTheme.sans(
                            size: 12,
                            weight: FontWeight.w600,
                            color: SwissColors.inkPrimary,
                          ),
                        ),
                      ),
                      if (!p.terjual)
                        OutlinedButton.icon(
                          onPressed: () {
                            widget.appState.deleteProduct(p.id);
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Iklan "${p.namaBarang}" telah dihapus.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 16,
                            color: SwissColors.dangerRose,
                          ),
                          label: Text(
                            'Tarik Iklan',
                            style: SwissTheme.sans(
                              size: 12,
                              weight: FontWeight.w700,
                              color: SwissColors.dangerRose,
                            ),
                          ),
                        ),
                    ],
                  )
                : isWideBar
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _deliveryMethod == 'antar_admin'
                                      ? 'Estimasi Total (Termasuk Kurir & Rekber)'
                                      : 'Estimasi Total (COD Kampus + Rekber)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwissTheme.sans(
                                    size: 11,
                                    color: SwissColors.inkMuted,
                                  ),
                                ),
                                Text(
                                  SwissTheme.formatRupiah(_total),
                                  style: SwissTheme.display(
                                    size: 18,
                                    weight: FontWeight.w900,
                                    color: SwissColors.rauschCoral,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _handleChatSeller,
                              icon: const Icon(
                                Icons.chat_bubble_outline,
                                size: 17,
                              ),
                              label: Text(
                                'Chat Penjual',
                                maxLines: 1,
                                softWrap: false,
                                style: SwissTheme.display(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: SwissColors.inkPrimary,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                fixedSize: const Size.fromHeight(48),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 188,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: available ? _handleAddToCart : null,
                              icon: Icon(
                                inCart
                                    ? Icons.shopping_cart_checkout
                                    : Icons.add_shopping_cart_outlined,
                                size: 17,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  inCart ? 'Di Keranjang' : '+ Keranjang',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: SwissTheme.display(
                                    size: 13,
                                    weight: FontWeight.w700,
                                    color: available
                                        ? SwissColors.inkPrimary
                                        : SwissColors.zinc500,
                                  ),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                fixedSize: const Size(188, 48),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 188,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed:
                                  available ? _handleBuyNowCheckout : null,
                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 17,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  available ? 'Pesan Sekarang' : 'Stok Habis',
                                  maxLines: 1,
                                  softWrap: false,
                                  style: SwissTheme.display(
                                    size: 13,
                                    weight: FontWeight.w700,
                                    color: available
                                        ? Colors.white
                                        : SwissColors.zinc600,
                                  ),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                fixedSize: const Size(188, 48),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 46,
                            height: 46,
                            child: IconButton(
                              onPressed: _handleChatSeller,
                              tooltip: 'Chat Penjual',
                              style: IconButton.styleFrom(
                                fixedSize: const Size(46, 46),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                padding: EdgeInsets.zero,
                                side: const BorderSide(
                                  color: SwissColors.controlBorder,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: const Icon(
                                Icons.chat_bubble_outline,
                                size: 19,
                                color: SwissColors.inkPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: available ? _handleAddToCart : null,
                                icon: Icon(
                                  inCart
                                      ? Icons.shopping_cart_checkout
                                      : Icons.add_shopping_cart_outlined,
                                  size: 17,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    inCart ? 'Di Keranjang' : '+ Keranjang',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: SwissTheme.display(
                                      size: 13,
                                      weight: FontWeight.w700,
                                      color: available
                                          ? SwissColors.inkPrimary
                                          : SwissColors.zinc500,
                                    ),
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  fixedSize: const Size.fromHeight(46),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SizedBox(
                              height: 46,
                              child: ElevatedButton.icon(
                                onPressed:
                                    available ? _handleBuyNowCheckout : null,
                                icon: const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 17,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    available ? 'Pesan Sekarang' : 'Stok Habis',
                                    maxLines: 1,
                                    softWrap: false,
                                    style: SwissTheme.display(
                                      size: 13,
                                      weight: FontWeight.w700,
                                      color: available
                                          ? Colors.white
                                          : SwissColors.zinc600,
                                    ),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  fixedSize: const Size.fromHeight(46),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                ),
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
}
