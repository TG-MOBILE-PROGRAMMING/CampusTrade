import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'cart_screen.dart';
import 'chat_inbox_screen.dart';
import 'chat_room_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';
import 'sell_product_screen.dart';

/// ============================================================================
/// PROFILE SCREEN (AKUN MAHASISWA, WISHLIST, KERANJANG, & IKLAN SAYA)
/// ============================================================================
class ProfileScreen extends StatefulWidget {
  final CampusTradeState appState;
  final VoidCallback? onBackToCatalog;

  const ProfileScreen({
    super.key,
    required this.appState,
    this.onBackToCatalog,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final UserModel? user = widget.appState.currentUser;

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          'Akun & Profil Mahasiswa',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
        leading: widget.onBackToCatalog != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
                tooltip: 'Kembali ke Katalog',
                onPressed: widget.onBackToCatalog,
              )
            : (Navigator.of(context).canPop()
                ? IconButton(
                    icon: const Icon(Icons.arrow_back,
                        color: SwissColors.inkPrimary),
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null),
      ),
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
              constraints: const BoxConstraints(maxWidth: 780),
              child: user == null ? _buildGuestView() : _buildLoggedInView(user),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuestView() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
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
                decoration: BoxDecoration(
                  color: SwissColors.rauschCoral.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline,
                  size: 34,
                  color: SwissColors.rauschCoral,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Anda Sedang dalam Mode Tamu',
                textAlign: TextAlign.center,
                style: SwissTheme.display(size: 18, weight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Tanpa login Anda hanya dapat melihat katalog dan peta titik COD. Masuk atau daftar akun mahasiswa untuk menambah keranjang, melakukan checkout Rekber, dan memasang iklan.',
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
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AuthScreen(appState: widget.appState),
                      ),
                    );
                  },
                  icon: const Icon(Icons.login, size: 18),
                  label: const Text('Masuk atau Daftar Akun Mahasiswa'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildTrustHighlights(),
      ],
    );
  }

  Widget _buildLoggedInView(UserModel user) {
    final bool isAdmin = user.role == 'admin';
    final List<ProductModel> myProducts =
        widget.appState.products.where((p) => p.userId == user.id).toList();
    final List<ProductModel> myWishlist = widget.appState.products
        .where((p) => widget.appState.isFavorite(p.id))
        .toList();
    final int myOrdersCount = widget.appState.myBuyerOrders.length +
        widget.appState.mySellerOrders.length;
    final int myCartCount = widget.appState.cartCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SwissColors.canvasPure,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: SwissColors.borderHairline),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: isAdmin
                    ? SwissColors.escrowIndigo
                    : SwissColors.rauschCoral.withValues(alpha: 0.12),
                child: Text(
                  user.initials,
                  style: SwissTheme.mono(
                    size: 17,
                    weight: FontWeight.w800,
                    color: isAdmin ? Colors.white : SwissColors.rauschCoral,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.nama,
                            style: SwissTheme.display(
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (user.statusVerifikasi == 'approved')
                          const Icon(
                            Icons.verified,
                            size: 15,
                            color: SwissColors.verifiedEmerald,
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${user.username} • NIM: ${user.nim}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.jurusan,
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.inkMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildVerificationStatusCard(user),
        const SizedBox(height: 16),
        if (isAdmin) ...[
          InkWell(
            onTap: () => widget.appState.navigateTo('admin'),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SwissColors.adminVoid,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SwissColors.escrowIndigo),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.admin_panel_settings,
                    color: SwissColors.linearLavender,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Portal Admin CMS CampusTrade',
                          style: SwissTheme.display(
                            size: 13,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Kelola pesanan Rekber, kurasi QC barang, dan verifikasi KTM.',
                          style: SwissTheme.sans(
                            size: 11,
                            color: SwissColors.adminTextLow,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: Colors.white54,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        _buildMenuCard(
          title: 'BELANJA & PENJUALAN SAYA',
          items: [
            _MenuItem(
              icon: Icons.shopping_cart_outlined,
              label: 'Keranjang Belanja ($myCartCount)',
              subtitle: 'Pilih barang di keranjang untuk lanjut ke Checkout',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CartScreen(appState: widget.appState),
                  ),
                );
              },
            ),
            _MenuItem(
              icon: Icons.receipt_long_outlined,
              label: 'Pesanan & Transaksi ($myOrdersCount)',
              subtitle: 'Lacak pembayaran Rekber, jadwal COD, & penjualan masuk',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrdersScreen(appState: widget.appState),
                  ),
                );
              },
            ),
            _MenuItem(
              icon: Icons.favorite_border,
              label: 'Wishlist Disimpan (${myWishlist.length})',
              subtitle: 'Daftar barang kos yang Anda tandai',
              onTap: () => _openWishlistPage(),
            ),
            _MenuItem(
              icon: Icons.add_circle_outline,
              label: 'Pasang Iklan Barang Kos',
              subtitle: widget.appState.canSellProduct
                  ? 'Jual perabotan atau inventaris kos Anda'
                  : 'Menunggu persetujuan verifikasi KTM oleh Admin',
              onTap: () {
                if (!widget.appState.canSellProduct) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Fitur pasang iklan hanya aktif setelah KTM Anda disetujui Admin.',
                      ),
                    ),
                  );
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        SellProductScreen(appState: widget.appState),
                  ),
                );
              },
            ),
            _MenuItem(
              icon: Icons.storefront_outlined,
              label: 'Iklan Barang Saya (${myProducts.length})',
              subtitle: 'Pantau status persetujuan QC dan kelola stok',
              onTap: () => _openMyListingsPage(),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildMenuCard(
          title: 'BANTUAN & SESI AKUN',
          items: [
            _MenuItem(
              icon: Icons.chat_bubble_outline,
              label: widget.appState.totalUnreadChatCount > 0
                  ? 'Pesan In-App (${widget.appState.totalUnreadChatCount} belum dibaca)'
                  : 'Pesan In-App',
              subtitle: 'Kelola chat dengan penjual, pembeli, dan Tim Rekber',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatInboxScreen(appState: widget.appState),
                  ),
                );
              },
            ),
            if (user.role != 'admin')
              _MenuItem(
                icon: Icons.support_agent_outlined,
                label: 'Chat Tim Rekber & Verifikator',
                subtitle: 'Hubungi Admin langsung melalui chat in-app',
                onTap: () {
                  final ChatThreadModel? thread =
                      widget.appState.openOrCreateAdminSupportChat();
                  if (thread == null) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatRoomScreen(
                        appState: widget.appState,
                        threadId: thread.id,
                      ),
                    ),
                  );
                },
              ),
            _MenuItem(
              icon: Icons.logout,
              label: 'Keluar dari Akun',
              subtitle: 'Kembali ke mode tamu hanya-baca katalog',
              isDestructive: true,
              onTap: () {
                widget.appState.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Anda telah keluar. Transaksi dikunci kembali ke Mode Tamu.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildVerificationStatusCard(UserModel user) {
    Color bg;
    Color accent;
    IconData icon;
    String title;
    String desc;

    if (user.statusVerifikasi == 'approved') {
      bg = SwissColors.emerald50;
      accent = SwissColors.verifiedEmerald;
      icon = Icons.verified_user;
      title = 'Akun Mahasiswa Terverifikasi Resmi';
      desc =
          'Berkas KTM telah disetujui. Anda memiliki akses penuh untuk checkout belanja dan memasang iklan barang.';
    } else if (user.statusVerifikasi == 'pending') {
      bg = SwissColors.amber50;
      accent = SwissColors.cautionAmber;
      icon = Icons.hourglass_top_outlined;
      title = 'Menunggu Verifikasi KTM oleh Admin';
      desc =
          'Anda sudah dapat berbelanja menggunakan Rekber, namun fitur pasang iklan menunggu berkas KTM disetujui.';
    } else {
      bg = SwissColors.rose50;
      accent = SwissColors.dangerRose;
      icon = Icons.cancel_outlined;
      title = 'Verifikasi KTM Ditolak';
      desc = user.catatanPenolakan ??
          'Foto kartu identitas kurang jelas. Hubungi Admin untuk pengajuan ulang.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 20),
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
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: SwissTheme.sans(
                    size: 11.5,
                    height: 1.35,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    required List<_MenuItem> items,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              title,
              style: SwissTheme.mono(
                size: 10,
                weight: FontWeight.w700,
                color: SwissColors.inkMuted,
              ),
            ),
          ),
          ...items.map(_buildMenuItemTile),
        ],
      ),
    );
  }

  Widget _buildMenuItemTile(_MenuItem item) {
    return ListTile(
      minVerticalPadding: 10,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: item.isDestructive
              ? SwissColors.rose100
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          item.icon,
          size: 18,
          color: item.isDestructive
              ? SwissColors.dangerRose
              : SwissColors.inkPrimary,
        ),
      ),
      title: Text(
        item.label,
        style: SwissTheme.display(
          size: 13,
          weight: FontWeight.w700,
          color: item.isDestructive
              ? SwissColors.dangerRose
              : SwissColors.inkPrimary,
        ),
      ),
      subtitle: Text(
        item.subtitle,
        style: SwissTheme.sans(size: 11.5, color: SwissColors.inkSecondary),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 13,
        color: SwissColors.inkMuted,
      ),
      onTap: item.onTap,
    );
  }

  void _openWishlistPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
          animation: widget.appState,
          builder: (ctx, _) {
            final wishlist = widget.appState.products
                .where((p) => widget.appState.isFavorite(p.id))
                .toList();
            return Scaffold(
              backgroundColor: SwissColors.canvasWarm,
              appBar: AppBar(
                backgroundColor: SwissColors.canvasPure,
                elevation: 0,
                title: Text(
                  'Wishlist Disimpan (${wishlist.length})',
                  style: SwissTheme.display(size: 16),
                ),
              ),
              body: wishlist.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'Belum ada barang di Wishlist Anda. Tekan ikon hati pada barang di katalog untuk menyimpannya.',
                          textAlign: TextAlign.center,
                          style: SwissTheme.sans(
                            size: 12.5,
                            color: SwissColors.inkSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: wishlist.length,
                      itemBuilder: (ctx, i) {
                        final p = wishlist[i];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: ProductImageBox(
                              imageUrl: p.foto,
                              productName: p.namaBarang,
                              category: p.kategori,
                              width: 48,
                              height: 48,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            title: Text(
                              p.namaBarang,
                              style: SwissTheme.display(
                                size: 13,
                                weight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${p.kategori} • ${SwissTheme.formatRupiah(p.harga)}',
                              style: SwissTheme.sans(size: 11.5),
                            ),
                            trailing: IconButton(
                              tooltip: 'Hapus dari Wishlist',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: SwissColors.dangerRose,
                              ),
                              onPressed: () =>
                                  widget.appState.toggleFavorite(p.id),
                            ),
                            onTap: () {
                              Navigator.of(ctx).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    appState: widget.appState,
                                    product: p,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }

  void _openMyListingsPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
          animation: widget.appState,
          builder: (ctx, _) {
            final uid = widget.appState.currentUser?.id;
            final listings = widget.appState.products
                .where((p) => p.userId == uid)
                .toList();
            return Scaffold(
              backgroundColor: SwissColors.canvasWarm,
              appBar: AppBar(
                backgroundColor: SwissColors.canvasPure,
                elevation: 0,
                title: Text(
                  'Iklan Barang Saya (${listings.length})',
                  style: SwissTheme.display(size: 16),
                ),
              ),
              body: listings.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          'Anda belum memiliki iklan barang. Gunakan menu "Pasang Iklan Barang Kos" untuk menawarkan barang Anda.',
                          textAlign: TextAlign.center,
                          style: SwissTheme.sans(
                            size: 12.5,
                            color: SwissColors.inkSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: listings.length,
                      itemBuilder: (ctx, i) {
                        final p = listings[i];
                        final String statusLabel = p.terjual
                            ? 'TERPESAN / TERJUAL'
                            : p.statusVerifikasi.toUpperCase();
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: ProductImageBox(
                              imageUrl: p.foto,
                              productName: p.namaBarang,
                              category: p.kategori,
                              width: 48,
                              height: 48,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            title: Text(
                              p.namaBarang,
                              style: SwissTheme.display(
                                size: 13,
                                weight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${SwissTheme.formatRupiah(p.harga)} • Status: $statusLabel',
                              style: SwissTheme.sans(size: 11.5),
                            ),
                            trailing: p.terjual
                                ? null
                                : IconButton(
                                    tooltip: 'Hapus iklan',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: SwissColors.dangerRose,
                                    ),
                                    onPressed: () =>
                                        widget.appState.deleteProduct(p.id),
                                  ),
                            onTap: () {
                              Navigator.of(ctx).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    appState: widget.appState,
                                    product: p,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTrustHighlights() {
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
            'HAK AKSES PENGGUNA CAMPUSTRADE',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          _buildTrustRow(
            Icons.visibility_outlined,
            'Tamu (Belum Login)',
            'Menelusuri katalog publik, pencarian filter, detail barang, dan radar titik COD.',
          ),
          _buildTrustRow(
            Icons.shopping_bag_outlined,
            'Mahasiswa Login',
            'Menyimpan keranjang belanja, melakukan checkout Rekber, menyimpan wishlist, dan melacak pesanan.',
          ),
          _buildTrustRow(
            Icons.verified,
            'Mahasiswa Terverifikasi KTM',
            'Akses penuh untuk memasang iklan barang kos dan menerima pembayaran penjualan.',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTrustRow(
    IconData icon,
    String title,
    String desc, {
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: SwissColors.verifiedEmerald),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SwissTheme.display(size: 12.5, weight: FontWeight.w700),
                ),
                Text(
                  desc,
                  style: SwissTheme.sans(
                    size: 11.5,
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
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });
}
