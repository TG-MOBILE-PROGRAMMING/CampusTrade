import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/geospatial_map_widget.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'cart_screen.dart';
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
      MaterialPageRoute(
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
      MaterialPageRoute(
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
        MaterialPageRoute(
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
              MaterialPageRoute(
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
      MaterialPageRoute(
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
      'Masuk akun terlebih dahulu untuk menghubungi penjual barang ini.',
    );
    if (!ok || !mounted) return;

    final String buyerName = widget.appState.currentUser?.nama ?? 'Mahasiswa';
    final String text =
        'Halo ${p.namaPenjual}, saya $buyerName dari CampusTrade berminat dengan barang "${p.namaBarang}" (${SwissTheme.formatRupiah(p.harga)}). Apakah unit masih siap COD di ${p.titikCod}?';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Format pesan ke penjual (${p.waPenjual}) disalin ke Clipboard.',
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

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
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
        elevation: 0,
        scrolledUnderElevation: 1,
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
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? SwissColors.rauschCoral : SwissColors.inkPrimary,
            ),
            tooltip: isFav ? 'Hapus dari Wishlist' : 'Simpan ke Wishlist',
            onPressed: _handleToggleFavorite,
          ),
          IconButton(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: SwissColors.rauschCoral,
              label: Text(
                '$cartCount',
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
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
      bottomNavigationBar: _buildStickyBottomBar(p, isOwnProduct),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 24 : 16,
            vertical: 18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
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
                  isDesktop ? _buildDesktopLayout(p) : _buildMobileLayout(p),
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
              'Mode Tamu: Anda sedang melihat katalog. Masuk akun mahasiswa untuk menambah ke keranjang atau lanjut ke Checkout.',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  ? 'Unit ini sedang dalam proses pesanan aktif / sudah terjual.'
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

  Widget _buildMobileLayout(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildImageHero(p),
        const SizedBox(height: 16),
        _buildPriceAndTitle(p),
        const SizedBox(height: 16),
        _buildSellerCard(p),
        const SizedBox(height: 16),
        DetailRouteMiniMap(product: p),
        const SizedBox(height: 16),
        _buildSpecificationsCard(p),
        const SizedBox(height: 16),
        _buildDescriptionCard(p),
        const SizedBox(height: 16),
        _buildDeliveryPreviewSelector(p),
        const SizedBox(height: 16),
        _buildEscrowTrustCard(),
        const SizedBox(height: 28),
      ],
    );
  }

  Widget _buildDesktopLayout(ProductModel p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildImageHero(p),
              const SizedBox(height: 16),
              DetailRouteMiniMap(product: p),
              const SizedBox(height: 16),
              _buildSellerCard(p),
              const SizedBox(height: 16),
              _buildEscrowTrustCard(),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPriceAndTitle(p),
              const SizedBox(height: 16),
              _buildDeliveryPreviewSelector(p),
              const SizedBox(height: 16),
              _buildSpecificationsCard(p),
              const SizedBox(height: 16),
              _buildDescriptionCard(p),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImageHero(ProductModel p) {
    return Container(
      width: double.infinity,
      height: 290,
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProductImageBox(
            imageUrl: p.foto,
            productName: p.namaBarang,
            category: p.kategori,
            height: 290,
            iconSize: 44,
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: SwissColors.inkPrimary,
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
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: SwissColors.canvasPure,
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
        ],
      ),
    );
  }

  Widget _buildPriceAndTitle(ProductModel p) {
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
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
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
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: SwissColors.inkSecondary,
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      '${p.distanceToCampusKm} km dari Kampus UPI YPTK',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            p.namaBarang,
            style: SwissTheme.display(
              size: 20,
              weight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                SwissTheme.formatRupiah(p.harga),
                style: SwissTheme.display(
                  size: 24,
                  weight: FontWeight.w900,
                  color: SwissColors.rauschCoral,
                ),
              ),
              if (p.savingsPercent > 0) ...[
                Text(
                  SwissTheme.formatRupiah(p.effectiveOriginalPrice),
                  style: SwissTheme.sans(
                    size: 13,
                    color: SwissColors.inkMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: SwissColors.rose100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Hemat ${p.savingsPercent}%',
                    style: SwissTheme.mono(
                      size: 10,
                      weight: FontWeight.w700,
                      color: SwissColors.dangerRose,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: SwissColors.borderHairline),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.handshake_outlined,
                size: 16,
                color: SwissColors.verifiedEmerald,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Titik COD utama: ${p.titikCod}',
                  style: SwissTheme.sans(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.verifiedEmerald,
                  ),
                ),
              ),
            ],
          ),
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
          Text(
            'IDENTITAS PENJUAL MAHASISWA',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: SwissColors.indigo100,
                child: Text(
                  initials,
                  style: SwissTheme.mono(
                    size: 13,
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
                              size: 14,
                              weight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.verified,
                          size: 14,
                          color: SwissColors.verifiedEmerald,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${p.jurusanPenjual} • NIM: ${p.nimPenjual}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Asal Kos: ${p.lokasiKos}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkPrimary,
                        weight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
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
                    height: 1.4,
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
      padding: const EdgeInsets.all(16),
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
          _buildSpecRow('Kondisi Fisik', p.kondisi),
          _buildSpecRow('Kategori', p.kategori),
          _buildSpecRow('Lokasi Kos Asal', p.lokasiKos),
          _buildSpecRow('Titik COD Utama', p.titikCod),
          _buildSpecRow('Opsi Penyerahan', deliveryLabel),
          _buildSpecRow('Laporan QC Admin', p.catatanQcAdmin, isLast: true),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: SwissTheme.sans(size: 11.5, color: SwissColors.inkSecondary),
            ),
          ),
          Expanded(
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
      ),
    );
  }

  Widget _buildDescriptionCard(ProductModel p) {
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
              size: 12.5,
              height: 1.5,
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
      padding: const EdgeInsets.all(16),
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
            InkWell(
              onTap: () => setState(() => _deliveryMethod = 'jemput_admin'),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _deliveryMethod == 'jemput_admin'
                      ? SwissColors.emerald50
                      : SwissColors.canvasPure,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _deliveryMethod == 'jemput_admin'
                        ? SwissColors.verifiedEmerald
                        : SwissColors.controlBorder,
                    width: _deliveryMethod == 'jemput_admin' ? 1.8 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _deliveryMethod == 'jemput_admin'
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _deliveryMethod == 'jemput_admin'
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
                            'Jemput Mandiri di Kampus (COD Gratis)',
                            style: SwissTheme.display(
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Titik temu: ${p.titikCod} (bisa disesuaikan di Checkout)',
                            style: SwissTheme.sans(
                              size: 11,
                              color: SwissColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'GRATIS',
                      style: SwissTheme.mono(
                        size: 11,
                        weight: FontWeight.w700,
                        color: SwissColors.verifiedEmerald,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (p.allowsPickup && p.allowsCourier) const SizedBox(height: 10),
          if (p.allowsCourier)
            InkWell(
              onTap: () => setState(() => _deliveryMethod = 'antar_admin'),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _deliveryMethod == 'antar_admin'
                      ? SwissColors.emerald50
                      : SwissColors.canvasPure,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _deliveryMethod == 'antar_admin'
                        ? SwissColors.verifiedEmerald
                        : SwissColors.controlBorder,
                    width: _deliveryMethod == 'antar_admin' ? 1.8 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _deliveryMethod == 'antar_admin'
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: _deliveryMethod == 'antar_admin'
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
                            'Diantar Kurir Mahasiswa ke Kos',
                            style: SwissTheme.display(
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Alamat lengkap kos diisi saat masuk halaman Checkout',
                            style: SwissTheme.sans(
                              size: 11,
                              color: SwissColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      SwissTheme.formatRupiah(estCourierFee),
                      style: SwissTheme.mono(
                        size: 11,
                        weight: FontWeight.w700,
                        color: SwissColors.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SwissColors.escrowBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SwissColors.borderHairline),
            ),
            child: Column(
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
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Divider(color: SwissColors.borderHairline),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Estimasi Total Checkout',
                      style: SwissTheme.display(
                        size: 13,
                        weight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      SwissTheme.formatRupiah(_total),
                      style: SwissTheme.display(
                        size: 15.5,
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

  Widget _buildPriceSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: SwissTheme.sans(
                  size: 11.5, color: SwissColors.inkSecondary),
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
      ),
    );
  }

  Widget _buildStickyBottomBar(ProductModel p, bool isOwnProduct) {
    final bool inCart = widget.appState.isInCart(p.id);
    final bool available = p.isAvailable;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: SwissColors.canvasPure,
        border: Border(top: BorderSide(color: SwissColors.borderHairline)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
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
                                    'Iklan "${p.namaBarang}" telah dihapus.'),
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
                : Row(
                    children: [
                      IconButton(
                        onPressed: _handleChatSeller,
                        tooltip: 'Chat Penjual',
                        style: IconButton.styleFrom(
                          side: const BorderSide(
                              color: SwissColors.controlBorder),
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
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: available ? _handleAddToCart : null,
                        icon: Icon(
                          inCart
                              ? Icons.shopping_cart_checkout
                              : Icons.add_shopping_cart_outlined,
                          size: 17,
                        ),
                        label: Text(inCart ? 'Di Keranjang' : '+ Keranjang'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: available ? _handleBuyNowCheckout : null,
                          icon:
                              const Icon(Icons.shopping_bag_outlined, size: 17),
                          label: Text(
                            available ? 'Pesan Sekarang' : 'Stok Habis',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.display(
                              size: 13,
                              weight: FontWeight.w700,
                              color: available
                                  ? Colors.white
                                  : SwissColors.zinc600,
                            ),
                          ),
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
}
