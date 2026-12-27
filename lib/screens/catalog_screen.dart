import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'cart_screen.dart';
import 'chat_inbox_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';
import 'radar_map_screen.dart';
import 'sell_product_screen.dart';

/// ============================================================================
/// CATALOG SCREEN (BERANDA ONLINE SHOP CAMPUSTRADE UPI YPTK PADANG)
/// ============================================================================
/// Pengunjung tanpa login (Tamu) bebas menelusuri katalog, mencari barang,
/// memfilter kategori/jarak, melihat peta radar COD, dan membaca detail produk.
/// Seluruh fitur transaksi (Keranjang, Wishlist, Pesan/Checkout, Jual, Pesanan)
/// dilindungi gerbang autentikasi.
class CatalogScreen extends StatefulWidget {
  final CampusTradeState appState;
  const CatalogScreen({super.key, required this.appState});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final PageController _bannerController = PageController();
  int _activeBannerIndex = 0;
  int _lastNavIndex = 0;
  int _tabDirection = 0;
  bool _isTopBarElevated = false;

  static const List<Map<String, dynamic>> _categories = [
    {'name': 'Semua', 'label': 'Semua Unit', 'icon': Icons.apps},
    {'name': 'Perabotan Kos', 'label': 'Perabotan Kos', 'icon': Icons.bed_outlined},
    {'name': 'Elektronik Kos', 'label': 'Elektronik', 'icon': Icons.electrical_services_outlined},
    {'name': 'Gadget & Komputer', 'label': 'Gadget & PC', 'icon': Icons.laptop_chromebook_outlined},
    {'name': 'Buku & Modul Kuliah', 'label': 'Buku & Modul', 'icon': Icons.menu_book_outlined},
    {'name': 'Peralatan Masak & Makan', 'label': 'Alat Masak', 'icon': Icons.soup_kitchen_outlined},
    {'name': 'Kendaraan & Aksesoris', 'label': 'Kendaraan & Helm', 'icon': Icons.two_wheeler_outlined},
    {'name': 'Fashion & Seragam Kuliah', 'label': 'Fashion Kuliah', 'icon': Icons.checkroom_outlined},
    {'name': 'Kebutuhan Harian & Hobi', 'label': 'Harian & Hobi', 'icon': Icons.sports_tennis_outlined},
  ];

  static const List<Map<String, String>> _promoBanners = [
    {
      'title': 'CampusTrade: Bursa Inventaris Kos Mahasiswa UPI YPTK',
      'subtitle':
          'Jual beli kasur, meja lipat, dispenser, dan modul kuliah antar mahasiswa Lubuk Begalung.',
      'badge': 'VERIFIKASI KTM & QC',
      'accent': 'emerald',
    },
    {
      'title': 'Bebas Ongkir Serah Terima di 7 Titik COD Kampus',
      'subtitle':
          'Serah terima aman di Lobi UCC, Gedung B Fasilkom, Perpustakaan, dan Pos Satpam Gerbang.',
      'badge': 'COD KAMPUS RP 0',
      'accent': 'coral',
    },
    {
      'title': 'Belanja Aman dengan Sistem Checkout Rekber',
      'subtitle':
          'Dana pembeli ditahan di rekening perantara CampusTrade hingga fisik barang selesai diperiksa.',
      'badge': 'REKBER TRANSPARAN',
      'accent': 'indigo',
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.appState.searchKeyword;
    _lastNavIndex = widget.appState.catalogTabIndex;
    _scrollController.addListener(_handleScrollElevation);
    widget.appState.addListener(_onStateChanged);
  }

  void _handleScrollElevation() {
    if (!_scrollController.hasClients) return;
    final bool elevated = _scrollController.offset > 6.0;
    if (elevated != _isTopBarElevated && mounted) {
      setState(() => _isTopBarElevated = elevated);
    }
  }

  void _onStateChanged() {
    if (mounted) {
      if (_searchController.text != widget.appState.searchKeyword) {
        _searchController.text = widget.appState.searchKeyword;
      }
      final int current = widget.appState.catalogTabIndex;
      if (current != _lastNavIndex) {
        _tabDirection = current > _lastNavIndex ? 1 : -1;
        _lastNavIndex = current;
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    _scrollController.removeListener(_handleScrollElevation);
    _searchController.dispose();
    _scrollController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  int get _currentNavIndex => widget.appState.catalogTabIndex;

  void _setNavIndex(int idx) {
    widget.appState.setCatalogTab(idx);
  }

  Future<bool> _requireLogin(String reason) async {
    if (widget.appState.isLoggedIn) return true;
    final bool? ok = await Navigator.of(context).push<bool>(
      SwissPageRoute(
        style: SwissRouteStyle.slideUp,
        builder: (_) => AuthScreen(
          appState: widget.appState,
          redirectReason: reason,
          stayOnCatalogForAdmin: true,
        ),
      ),
    );
    return ok == true && widget.appState.isLoggedIn;
  }

  Future<void> _handleOpenCart() async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk melihat keranjang belanja dan melakukan checkout.',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      SwissPageRoute(
        builder: (_) => CartScreen(appState: widget.appState),
      ),
    );
  }

  Future<void> _handleOpenWishlist() async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk menyimpan dan melihat daftar Wishlist Anda.',
    );
    if (!ok || !mounted) return;
    _setNavIndex(4);
  }

  Future<void> _handleOpenChatInbox() async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk membuka kotak masuk chat in-app.',
    );
    if (!ok || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatInboxScreen(appState: widget.appState),
      ),
    );
  }

  Future<void> _handleToggleFavoriteOnCard(ProductModel p) async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk menyimpan "${p.namaBarang}" ke Wishlist.',
    );
    if (!ok || !mounted) return;
    widget.appState.toggleFavorite(p.id);
  }

  Future<void> _handleQuickAddToCart(ProductModel p) async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk menambahkan "${p.namaBarang}" ke keranjang belanja.',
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
        content: Text('"${p.namaBarang}" masuk ke keranjang belanja.'),
        action: SnackBarAction(
          label: 'KERANJANG',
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

  Future<void> _handleSellAction() async {
    final bool ok = await _requireLogin(
      'Masuk akun mahasiswa terverifikasi terlebih dahulu untuk memasang iklan barang kos.',
    );
    if (!ok || !mounted) return;

    final user = widget.appState.currentUser;
    if (user == null) return;

    if (user.role != 'admin' && user.statusVerifikasi == 'pending') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Akun Anda masih menunggu verifikasi KTM oleh Admin. Fitur pasang iklan aktif setelah disetujui.',
          ),
        ),
      );
    } else if (user.role != 'admin' && user.statusVerifikasi == 'rejected') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(
            'Verifikasi KTM Anda ditolak. Buka tab Akun untuk menghubungi Admin.',
          ),
        ),
      );
    } else {
      Navigator.of(context).push(
        SwissPageRoute(
          style: SwissRouteStyle.slideUp,
          builder: (_) => SellProductScreen(appState: widget.appState),
        ),
      );
    }
  }

  Future<void> _handleOrdersTabTap() async {
    final bool ok = await _requireLogin(
      'Masuk akun terlebih dahulu untuk melihat daftar pesanan dan riwayat transaksi Anda.',
    );
    if (!ok || !mounted) return;
    _setNavIndex(3);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;

    Widget activeBody;
    if (_currentNavIndex == 1) {
      activeBody = RadarMapScreen(
        appState: widget.appState,
        onBackToCatalog: () => _setNavIndex(0),
      );
    } else if (_currentNavIndex == 3) {
      activeBody = OrdersScreen(
        appState: widget.appState,
        onBackToCatalog: () => _setNavIndex(0),
      );
    } else if (_currentNavIndex == 4) {
      activeBody = ProfileScreen(
        appState: widget.appState,
        onBackToCatalog: () => _setNavIndex(0),
      );
    } else {
      activeBody = _buildCatalogHomeBody(screenWidth, isDesktop);
    }

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      bottomNavigationBar: isDesktop ? null : _buildMobileBottomNav(),
      body: SwissTabSwitcher(
        tabKey: _currentNavIndex,
        direction: _tabDirection,
        child: activeBody,
      ),
    );
  }

  Widget _buildCatalogHomeBody(double screenWidth, bool isDesktop) {
    return SafeArea(
      top: true,
      bottom: !isDesktop,
      child: Column(
        children: [
          _buildMarketplaceTopBar(screenWidth),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSessionStatusBanner(),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isDesktop ? 24 : 16,
                          vertical: 14,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPromoCarousel(screenWidth),
                            const SizedBox(height: 16),
                            _buildTrustHighlightRow(isDesktop),
                            const SizedBox(height: 18),
                            _buildCategorySelector(),
                            const SizedBox(height: 16),
                            _buildFilterAndSortRow(screenWidth),
                            const SizedBox(height: 16),
                            _buildProductGrid(screenWidth),
                            const SizedBox(height: 28),
                            _buildCampusFooter(),
                          ],
                        ),
                      ),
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

  Widget _buildMarketplaceTopBar(double screenWidth) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double effectiveWidth = screenWidth / textScale;
    final bool isDesktop = screenWidth >= 960;
    final bool isCompactPhone = effectiveWidth < 370;
    final bool showBrandSubLabel = effectiveWidth >= 470;
    final UserModel? user = widget.appState.currentUser;
    final int favCount = widget.appState.favoriteProductIds.length;
    final int cartCount = widget.appState.cartCount;
    final int unreadChatCount = widget.appState.totalUnreadChatCount;
    final int activeOrderCount = widget.appState.myBuyerOrders
        .where((o) => o.status != 'selesai' && o.status != 'dibatalkan')
        .length;

    return AnimatedContainer(
      duration: SwissMotion.duration(context, SwissMotion.fast),
      curve: SwissMotion.curveOut,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 24 : 14,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        border: const Border(
          bottom: BorderSide(color: SwissColors.borderHairline),
        ),
        boxShadow: _isTopBarElevated
            ? [
                BoxShadow(
                  color: SwissColors.inkPrimary.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Location & Role Indicator Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: SwissColors.rauschCoral,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Zona Kampus: UPI YPTK Padang • Lubuk Begalung',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.mono(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: SwissColors.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (user != null && user.role == 'admin')
                    TextButton.icon(
                      onPressed: () => widget.appState.navigateTo('admin'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 32),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        backgroundColor: SwissColors.escrowIndigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      icon: const Icon(Icons.admin_panel_settings, size: 14),
                      label: Text(
                        'PORTAL ADMIN CMS',
                        style: SwissTheme.mono(
                          size: 9.5,
                          weight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else if (isDesktop)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          onPressed: () => _setNavIndex(1),
                          icon: const Icon(Icons.radar_outlined, size: 15),
                          label: Text(
                            'Radar Titik COD',
                            style: SwissTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: SwissColors.inkPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        TextButton.icon(
                          onPressed: _handleOrdersTabTap,
                          icon: Badge(
                            isLabelVisible: activeOrderCount > 0,
                            label: Text('$activeOrderCount'),
                            child: const Icon(
                                Icons.receipt_long_outlined, size: 15),
                          ),
                          label: Text(
                            'Pesanan Saya',
                            style: SwissTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: SwissColors.inkPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Brand + Search + Cart + Wishlist + Desktop CTAs
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      widget.appState.resetAllFilters();
                      _setNavIndex(0);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: SwissColors.rauschCoral,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.swap_horiz,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          if (!isCompactPhone) ...[
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CampusTrade',
                                  style: SwissTheme.display(
                                    size: showBrandSubLabel ? 15 : 13.5,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                if (showBrandSubLabel)
                                  Text(
                                    'ONLINE SHOP KAMPUS',
                                    style: SwissTheme.mono(
                                      size: 8,
                                      weight: FontWeight.w700,
                                      color: SwissColors.inkMuted,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Search Bar (44px accessible height)
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) =>
                            widget.appState.setSearchKeyword(val),
                        textAlignVertical: TextAlignVertical.center,
                        style: SwissTheme.sans(
                          size: 12.5,
                          color: SwissColors.inkPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 0,
                          ),
                          hintText: 'Cari kasur, dispenser, meja, buku...',
                          hintStyle: SwissTheme.sans(
                            size: 12,
                            color: SwissColors.inkMuted,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 18,
                            color: SwissColors.inkSecondary,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Bersihkan pencarian',
                                  icon: const Icon(
                                    Icons.clear,
                                    size: 16,
                                    color: SwissColors.inkSecondary,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    widget.appState.setSearchKeyword('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  IconButton(
                    tooltip: 'Pesan In-App',
                    onPressed: _handleOpenChatInbox,
                    icon: Badge(
                      isLabelVisible: unreadChatCount > 0,
                      backgroundColor: SwissColors.rauschCoral,
                      label: Text(
                        '$unreadChatCount',
                        style:
                            const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                      child: const Icon(
                        Icons.chat_bubble_outline,
                        color: SwissColors.inkPrimary,
                        size: 21,
                      ),
                    ),
                  ),

                  // Shopping Cart Icon Button
                  IconButton(
                    tooltip: 'Keranjang Belanja',
                    onPressed: _handleOpenCart,
                    icon: SwissAnimatedBadge(
                      count: cartCount,
                      backgroundColor: SwissColors.rauschCoral,
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: SwissColors.inkPrimary,
                        size: 22,
                      ),
                    ),
                  ),

                  // Wishlist Icon Button
                  IconButton(
                    tooltip: 'Wishlist Disimpan',
                    onPressed: _handleOpenWishlist,
                    icon: SwissAnimatedBadge(
                      count: favCount,
                      backgroundColor: SwissColors.escrowIndigo,
                      child: const Icon(
                        Icons.favorite_border,
                        color: SwissColors.inkPrimary,
                        size: 22,
                      ),
                    ),
                  ),

                  if (isDesktop) ...[
                    const SizedBox(width: 6),
                    ElevatedButton.icon(
                      onPressed: _handleSellAction,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Pasang Iklan'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        if (user == null) {
                          Navigator.of(context).push(
                            SwissPageRoute(
                              builder: (_) =>
                                  AuthScreen(appState: widget.appState),
                            ),
                          );
                        } else {
                          _setNavIndex(4);
                        }
                      },
                      icon: Icon(
                        user != null ? Icons.person : Icons.login,
                        size: 16,
                      ),
                      label: Text(
                        user != null ? '@${user.username}' : 'Masuk / Daftar',
                        style: SwissTheme.display(
                          size: 12,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionStatusBanner() {
    final user = widget.appState.currentUser;

    if (user == null) {
      return Container(
        width: double.infinity,
        color: SwissColors.escrowBg,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Row(
              children: [
                const Icon(
                  Icons.visibility_outlined,
                  size: 16,
                  color: SwissColors.escrowIndigo,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mode Tamu: Anda dapat melihat katalog & radar COD. Masuk akun untuk transaksi & keranjang.',
                    style: SwissTheme.sans(
                      size: 11.5,
                      color: SwissColors.inkPrimary,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AuthScreen(appState: widget.appState),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    minimumSize: const Size(56, 36),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  child: Text(
                    'Masuk',
                    style: SwissTheme.display(
                      size: 12,
                      weight: FontWeight.w800,
                      color: SwissColors.rauschCoral,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (user.statusVerifikasi == 'pending') {
      return Container(
        width: double.infinity,
        color: SwissColors.amber100,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Row(
              children: [
                const Icon(
                  Icons.hourglass_top_outlined,
                  size: 16,
                  color: SwissColors.amber800,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Akun @${user.username} menunggu verifikasi KTM. Anda sudah dapat memesan barang; fitur pasang iklan aktif setelah KTM disetujui.',
                    style: SwissTheme.sans(
                      size: 11.5,
                      color: SwissColors.amber900,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildPromoCarousel(double screenWidth) {
    final bool isMobile = screenWidth < 768;
    final double baseHeight = isMobile ? 142.0 : 156.0;
    final double scaledHeight =
        MediaQuery.textScalerOf(context).scale(baseHeight).clamp(142.0, 260.0);

    return Container(
      height: scaledHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PageView.builder(
            controller: _bannerController,
            itemCount: _promoBanners.length,
            onPageChanged: (idx) => setState(() => _activeBannerIndex = idx),
            itemBuilder: (context, idx) {
              final b = _promoBanners[idx];
              Color bgColor;
              if (b['accent'] == 'coral') {
                bgColor = const Color(0xFF9F1239);
              } else if (b['accent'] == 'indigo') {
                bgColor = const Color(0xFF3730A3);
              } else {
                bgColor = const Color(0xFF065F46);
              }

              return Container(
                color: bgColor,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              b['badge']!,
                              style: SwissTheme.mono(
                                size: 9.5,
                                weight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            b['title']!,
                            style: SwissTheme.display(
                              size: isMobile ? 15 : 18,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            b['subtitle']!,
                            style: SwissTheme.sans(
                              size: isMobile ? 11 : 12,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      idx == 0
                          ? Icons.inventory_2_outlined
                          : (idx == 1
                              ? Icons.handshake_outlined
                              : Icons.shield_outlined),
                      size: isMobile ? 46 : 60,
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 8,
            right: 14,
            child: Row(
              children: List.generate(
                _promoBanners.length,
                (i) {
                  final bool isActive = _activeBannerIndex == i;
                  return Semantics(
                    button: true,
                    label: 'Slide informasi ${i + 1} dari ${_promoBanners.length}',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        _bannerController.animateToPage(
                          i,
                          duration: SwissMotion.duration(
                              context, SwissMotion.page),
                          curve: SwissMotion.curveOut,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 3, vertical: 4),
                        child: AnimatedContainer(
                          duration: SwissMotion.duration(
                              context, SwissMotion.normal),
                          curve: SwissMotion.curveOut,
                          width: isActive ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isActive ? Colors.white : Colors.white54,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustHighlightRow(bool isDesktop) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool useFourCols = isDesktop && textScale <= 1.25;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: useFourCols
          ? Row(
              children: [
                Expanded(
                  child: Center(
                    child: _buildTrustItem(
                      Icons.verified,
                      'Penjual Terverifikasi KTM',
                      flexible: true,
                    ),
                  ),
                ),
                Container(
                    width: 1, height: 18, color: SwissColors.borderHairline),
                Expanded(
                  child: Center(
                    child: _buildTrustItem(
                      Icons.security,
                      'Checkout Rekber Transparan',
                      flexible: true,
                    ),
                  ),
                ),
                Container(
                    width: 1, height: 18, color: SwissColors.borderHairline),
                Expanded(
                  child: Center(
                    child: _buildTrustItem(
                      Icons.place,
                      'COD Kampus UPI YPTK Rp 0',
                      flexible: true,
                    ),
                  ),
                ),
                Container(
                    width: 1, height: 18, color: SwissColors.borderHairline),
                Expanded(
                  child: Center(
                    child: _buildTrustItem(
                      Icons.delivery_dining,
                      'Kurir Antar Kos Lubeg',
                      flexible: true,
                    ),
                  ),
                ),
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTrustItem(Icons.verified, 'Verifikasi KTM'),
                  const SizedBox(width: 16),
                  _buildTrustItem(Icons.security, 'Checkout Rekber'),
                  const SizedBox(width: 16),
                  _buildTrustItem(Icons.place, 'COD Kampus Rp 0'),
                  const SizedBox(width: 16),
                  _buildTrustItem(Icons.delivery_dining, 'Kurir Kos Lubeg'),
                ],
              ),
            ),
    );
  }

  Widget _buildTrustItem(IconData icon, String text, {bool flexible = false}) {
    final textWidget = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: SwissTheme.sans(
        size: 11.5,
        weight: FontWeight.w600,
        color: SwissColors.inkPrimary,
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: SwissColors.verifiedEmerald),
        const SizedBox(width: 6),
        if (flexible) Flexible(child: textWidget) else textWidget,
      ],
    );
  }

  Widget _buildCategorySelector() {
    final String currentCategory = widget.appState.selectedCategory;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: _categories.map((c) {
          final bool isSelected = currentCategory == c['name'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => widget.appState.setCategory(c['name']!),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: SwissMotion.duration(context, SwissMotion.fast),
                curve: SwissMotion.curveOut,
                constraints: const BoxConstraints(minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? SwissColors.inkPrimary
                      : SwissColors.canvasPure,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? SwissColors.inkPrimary
                        : SwissColors.controlBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      c['icon'] as IconData,
                      size: 16,
                      color:
                          isSelected ? Colors.white : SwissColors.inkSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      c['label']!,
                      style: SwissTheme.sans(
                        size: 11.5,
                        weight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color:
                            isSelected ? Colors.white : SwissColors.inkPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFilterAndSortRow(double screenWidth) {
    final String currentRadius = widget.appState.selectedRadiusKm;
    final String currentSort = widget.appState.sortOption;
    final int productCount = widget.appState.filteredCatalogProducts.length;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildRadiusChip('Semua ($productCount)', 'all', currentRadius),
                _buildRadiusChip('< 500m', '0.5', currentRadius),
                _buildRadiusChip('< 1 KM', '1', currentRadius),
                _buildRadiusChip('< 2 KM', '2', currentRadius),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: SwissColors.canvasPure,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: SwissColors.controlBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentSort,
              icon: const Icon(
                Icons.sort,
                size: 16,
                color: SwissColors.inkSecondary,
              ),
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: SwissColors.inkPrimary,
              ),
              items: const [
                DropdownMenuItem(value: 'terbaru', child: Text('Terbaru')),
                DropdownMenuItem(value: 'termurah', child: Text('Termurah')),
                DropdownMenuItem(value: 'termahal', child: Text('Termahal')),
                DropdownMenuItem(value: 'terdekat', child: Text('Terdekat')),
              ],
              onChanged: (val) {
                if (val != null) widget.appState.setSortOption(val);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadiusChip(String label, String value, String current) {
    final bool active = current == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        selected: active,
        label: Text(label),
        labelStyle: SwissTheme.sans(
          size: 11,
          weight: active ? FontWeight.w700 : FontWeight.w600,
          color: active ? Colors.white : SwissColors.inkPrimary,
        ),
        backgroundColor: SwissColors.canvasPure,
        selectedColor: SwissColors.rauschCoral,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(
          color: active ? SwissColors.rauschCoral : SwissColors.controlBorder,
        ),
        onSelected: (_) => widget.appState.setRadiusFilter(value),
      ),
    );
  }

  Widget _buildProductGrid(double screenWidth) {
    final List<ProductModel> products = widget.appState.filteredCatalogProducts;

    if (products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: SwissColors.canvasPure,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: SwissColors.borderHairline),
        ),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off,
                size: 32,
                color: SwissColors.inkMuted,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Tidak Ada Barang yang Cocok dengan Filter',
              textAlign: TextAlign.center,
              style: SwissTheme.display(size: 15, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Ubah kata kunci pencarian, pilih kategori Semua Unit, atau perluas filter radius jarak dari kampus.',
              textAlign: TextAlign.center,
              style: SwissTheme.sans(size: 12, color: SwissColors.inkSecondary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                widget.appState.resetAllFilters();
              },
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Reset Semua Filter'),
            ),
          ],
        ),
      );
    }

    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double effectiveWidth = screenWidth / textScale;

    int crossAxisCount = 2;
    if (effectiveWidth >= 1080) {
      crossAxisCount = 4;
    } else if (effectiveWidth >= 680) {
      crossAxisCount = 3;
    } else if (effectiveWidth < 340) {
      crossAxisCount = 1;
    }

    final String filterSig =
        '${widget.appState.selectedCategory}_${widget.appState.selectedRadiusKm}_${widget.appState.sortOption}';

    return SwissResponsiveGrid(
      crossAxisCount: crossAxisCount,
      spacing: 14,
      runSpacing: 14,
      children: List.generate(products.length, (index) {
        final ProductModel p = products[index];
        return SwissStaggeredItem(
          key: ValueKey<String>('${filterSig}_${p.id}'),
          index: index,
          child: _buildProductCard(p),
        );
      }),
    );
  }

  Widget _buildProductCard(ProductModel p) {
    final bool isFav = widget.appState.isFavorite(p.id);
    final bool inCart = widget.appState.isInCart(p.id);
    final bool isOwn = widget.appState.currentUser != null &&
        p.userId == widget.appState.currentUser!.id;

    return SwissInteractiveCard(
      builder: (context, isHovered) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 1.25,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRect(
                        child: Hero(
                          tag: SwissMotion.productHeroTag(p.id),
                          child: SwissHoverImageZoom(
                            isHovered: isHovered,
                            child: ProductImageBox(
                              imageUrl: p.foto,
                              productName: p.namaBarang,
                              category: p.kategori,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: SwissColors.inkPrimary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified,
                                size: 10,
                                color: SwissColors.emerald400,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'QC LULUS',
                                style: SwissTheme.mono(
                                  size: 8.5,
                                  weight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: isFav
                                ? 'Hapus dari Wishlist'
                                : 'Simpan ke Wishlist',
                            icon: SwissAnimatedHeartIcon(
                              isFavorite: isFav,
                              size: 18,
                            ),
                            onPressed: () => _handleToggleFavoriteOnCard(p),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.namaBarang,
                        style: SwissTheme.display(
                          size: 13,
                          weight: FontWeight.w700,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 12,
                            color: SwissColors.inkSecondary,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              '${p.lokasiKos} • ${p.distanceToCampusKm} km',
                              style: SwissTheme.sans(
                                size: 10.5,
                                color: SwissColors.inkSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        SwissTheme.formatRupiah(p.harga),
                        style: SwissTheme.display(
                          size: 15,
                          weight: FontWeight.w900,
                          color: SwissColors.rauschCoral,
                        ),
                      ),
                      if (p.savingsPercent > 0) ...[
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 5,
                          children: [
                            Text(
                              SwissTheme.formatRupiah(p.effectiveOriginalPrice),
                              style: SwissTheme.sans(
                                size: 10.5,
                                color: SwissColors.inkMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            Text(
                              '-${p.savingsPercent}%',
                              style: SwissTheme.mono(
                                size: 10,
                                weight: FontWeight.w700,
                                color: SwissColors.dangerRose,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: isOwn
                ? Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Iklan Barang Anda',
                      style: SwissTheme.sans(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: () => _handleQuickAddToCart(p),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(
                      inCart
                          ? Icons.shopping_cart_checkout
                          : Icons.add_shopping_cart_outlined,
                      size: 15,
                    ),
                    label: Text(
                      inCart ? 'Lihat Keranjang' : '+ Keranjang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SwissTheme.sans(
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

  Widget _buildCampusFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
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
                Icons.school_outlined,
                size: 20,
                color: SwissColors.rauschCoral,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'CampusTrade: Bursa Inventaris Mahasiswa UPI YPTK',
                  style: SwissTheme.display(size: 14, weight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Platform jual beli inventaris dan perabotan kos mahasiswa di area Kampus UPI YPTK Padang & Lubuk Begalung dengan kurasi fisik QC, peta titik COD resmi, dan sistem pembayaran Rekber.',
            style: SwissTheme.sans(
              size: 11.5,
              height: 1.45,
              color: SwissColors.inkSecondary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: SwissColors.borderHairline),
          const SizedBox(height: 8),
          Text(
            '© 2026 CampusTrade UPI YPTK Padang • Lubuk Begalung',
            style: SwissTheme.mono(size: 10, color: SwissColors.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomNav() {
    final int activeOrders = widget.appState.myBuyerOrders
        .where((o) => o.status != 'selesai' && o.status != 'dibatalkan')
        .length;

    return Container(
      decoration: const BoxDecoration(
        color: SwissColors.canvasPure,
        border: Border(top: BorderSide(color: SwissColors.borderHairline)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: _buildBottomNavItem(
                    0,
                    Icons.storefront_outlined,
                    Icons.storefront,
                    'Katalog',
                    onTap: () => _setNavIndex(0),
                  ),
                ),
                Expanded(
                  child: _buildBottomNavItem(
                    1,
                    Icons.radar_outlined,
                    Icons.radar,
                    'Radar',
                    onTap: () => _setNavIndex(1),
                  ),
                ),
                _buildBottomSellButton(),
                Expanded(
                  child: _buildBottomNavItem(
                    3,
                    Icons.receipt_long_outlined,
                    Icons.receipt_long,
                    'Pesanan',
                    badgeCount: activeOrders,
                    onTap: _handleOrdersTabTap,
                  ),
                ),
                Expanded(
                  child: _buildBottomNavItem(
                    4,
                    Icons.person_outline,
                    Icons.person,
                    'Akun',
                    onTap: () => _setNavIndex(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    int index,
    IconData unselectedIcon,
    IconData selectedIcon,
    String label, {
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    final bool active = _currentNavIndex == index;
    final Duration fast = SwissMotion.duration(context, SwissMotion.fast);
    final bool reduce = SwissMotion.reduceMotion(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: AnimatedContainer(
          duration: fast,
          curve: SwissMotion.curveOut,
          margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          decoration: BoxDecoration(
            color: active
                ? SwissColors.rauschCoral.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: fast,
                curve: SwissMotion.curveOut,
                width: active ? 22 : 0,
                height: 2.5,
                margin: const EdgeInsets.only(bottom: 3),
                decoration: BoxDecoration(
                  color: SwissColors.rauschCoral,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SwissAnimatedBadge(
                count: badgeCount,
                backgroundColor: SwissColors.rauschCoral,
                child: AnimatedScale(
                  scale: (!reduce && active) ? 1.08 : 1.0,
                  duration: fast,
                  curve: SwissMotion.curveOut,
                  child: AnimatedSwitcher(
                    duration: fast,
                    child: Icon(
                      active ? selectedIcon : unselectedIcon,
                      key: ValueKey<bool>(active),
                      color: active
                          ? SwissColors.rauschCoral
                          : SwissColors.inkSecondary,
                      size: 21,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SwissTheme.sans(
                  size: 10,
                  weight: active ? FontWeight.w700 : FontWeight.w600,
                  color: active
                      ? SwissColors.rauschCoral
                      : SwissColors.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSellButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SwissPressScale(
        child: InkWell(
          onTap: _handleSellAction,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: SwissColors.rauschCoral,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add, color: Colors.white, size: 18),
                const SizedBox(width: 2),
                Text(
                  'Jual',
                  style: SwissTheme.display(
                    size: 11.5,
                    weight: FontWeight.w700,
                    color: Colors.white,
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
