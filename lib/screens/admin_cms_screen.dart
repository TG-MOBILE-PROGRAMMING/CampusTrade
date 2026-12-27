import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/geospatial_map_widget.dart';
import '../widgets/product_image_box.dart';
import 'admin_detail_pages.dart';
import 'auth_screen.dart';
import 'chat_inbox_screen.dart';
import 'sell_product_screen.dart';

/// ============================================================================
/// ADMIN CMS CONSOLE: 6 ONLINE-SHOP OPERATIONAL MODULES (WCAG AA DARK CONSOLE)
/// ============================================================================
/// 1. Ringkasan & Trafik     : Antrean tindakan prioritas, KPI Rekber, & grafik nyata
/// 2. Transaksi & Rekber     : Verifikasi pembayaran, penjadwalan COD/kurir, & pencairan
/// 3. Inventaris & QC Barang : Inspeksi fisik, persetujuan/penolakan QC, & tambah unit
/// 4. Verifikasi KTM & User  : Pemeriksaan berkas KTM/KRS, tambah/edit akun, & sandi
/// 5. Zona Titik COD Resmi   : Pemetaan pinpoint titik temu aman & status aktif/nonaktif
/// 6. Tarif Fee & Ongkir     : Konfigurasi biaya Rekber, ongkir kurir, & rekening bank
class AdminCmsScreen extends StatefulWidget {
  final CampusTradeState appState;
  const AdminCmsScreen({super.key, required this.appState});

  @override
  State<AdminCmsScreen> createState() => _AdminCmsScreenState();
}

class _AdminCmsScreenState extends State<AdminCmsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isSidebarCollapsed = false;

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

  String get _currentTabLabel {
    switch (widget.appState.currentAdminTab) {
      case 'orders':
        return 'Transaksi & Rekber';
      case 'products':
        return 'Inventaris & QC Barang';
      case 'users':
        return 'Verifikasi KTM & User';
      case 'chat':
        return 'Chat & Dukungan In-App';
      case 'cod_spots':
        return 'Zona Titik COD Resmi';
      case 'settings':
        return 'Tarif Fee & Ongkir';
      default:
        return 'Ringkasan & Trafik';
    }
  }

  String get _currentTabSubtitle {
    switch (widget.appState.currentAdminTab) {
      case 'orders':
        return 'Verifikasi Pembayaran Checkout, Jadwal COD/Kurir, & Pencairan Dana Penjual';
      case 'products':
        return 'Inspeksi Kelayakan Fisik Barang Kos & Moderasi Katalog Publik';
      case 'users':
        return 'Validasi Kartu Tanda Mahasiswa (KTM/KRS) & Manajemen Otoritas Akun';
      case 'chat':
        return 'Koordinasi Rekber, Pembeli, Penjual, & Bantuan Verifikasi KTM Secara Langsung';
      case 'cod_spots':
        return 'Pengelolaan Titik Serah Terima Aman di Sekitar Kampus UPI YPTK';
      case 'settings':
        return 'Pengaturan Tarif Rekber, Formula Kurir Kos, & Rekening Bersama';
      default:
        return 'Pusat Kendali Operasional Online Shop & Rekber CampusTrade';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.appState.currentUser;
    if (user == null || user.role != 'admin') {
      return Theme(
        data: SwissTheme.darkAdminTheme,
        child: Scaffold(
          backgroundColor: SwissColors.adminVoid,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: SwissColors.adminPanel,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: SwissColors.adminHairline),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_person_outlined,
                        size: 42,
                        color: SwissColors.adminTextRose,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Akses Terkunci Khusus Administrator',
                        textAlign: TextAlign.center,
                        style: SwissTheme.display(
                          size: 17,
                          color: SwissColors.adminTextHigh,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user == null
                            ? 'Anda belum masuk akun. Masuk menggunakan kredensial Administrator untuk membuka Konsol Operasional CampusTrade.'
                            : 'Akun @${user.username} berperan sebagai Mahasiswa dan tidak memiliki izin membuka Konsol Admin CMS.',
                        textAlign: TextAlign.center,
                        style: SwissTheme.sans(
                          size: 12,
                          height: 1.45,
                          color: SwissColors.adminTextLow,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (user == null) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AuthScreen(
                                    appState: widget.appState,
                                    redirectReason:
                                        'Masuk dengan akun @admin untuk mengelola konsol Rekber & QC.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.login, size: 18),
                            label: const Text('Masuk Akun Administrator'),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              widget.appState.navigateTo('catalog'),
                          icon: const Icon(Icons.storefront_outlined, size: 17),
                          label: const Text('Kembali ke Katalog Publik'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 1024;
    final double sidebarWidth = _isSidebarCollapsed ? 76 : 258;

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: SwissColors.adminVoid,
        drawer: isDesktop
            ? null
            : Drawer(
                backgroundColor: SwissColors.adminPanel,
                clipBehavior: Clip.antiAlias,
                shape: const RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.horizontal(right: Radius.circular(16)),
                ),
                child: SafeArea(
                  child: _buildSidebar(isDrawer: true, collapsed: false),
                ),
              ),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop)
                Container(
                  width: sidebarWidth,
                  decoration: const BoxDecoration(
                    color: SwissColors.adminPanel,
                    border: Border(
                      right: BorderSide(color: SwissColors.adminHairline),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildSidebar(
                    isDrawer: false,
                    collapsed: _isSidebarCollapsed,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    _buildAdminNavbar(isDesktop),
                    if (!isDesktop) _buildMobileQuickTabsBar(),
                    _buildFlashBanner(isDesktop),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double gutter = isDesktop ? 24 : 16;
                          final double contentWidth = math.min(
                            constraints.maxWidth - gutter * 2,
                            1200.0,
                          );
                          return SingleChildScrollView(
                            padding: EdgeInsets.all(gutter),
                            child: Center(
                              child: SizedBox(
                                width: contentWidth,
                                child: _buildActiveTabContent(contentWidth),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar({required bool isDrawer, required bool collapsed}) {
    final s = widget.appState;
    final int pendingOrders = s.countPendingOrders;
    final int pendingProd = s.countPendingProducts;
    final int pendingKtm = s.countPendingUsers;

    return Container(
      color: SwissColors.adminPanel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Brand & Collapse Toggle Header
          Container(
            height: 64,
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 8 : 14),
            decoration: const BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: SwissColors.adminHairline)),
            ),
            child: Row(
              mainAxisAlignment: collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.spaceBetween,
              children: [
                if (!collapsed)
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        if (isDrawer) Navigator.pop(context);
                        s.setAdminTab('dashboard');
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: SwissColors.adminPrimaryBtn,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'CT',
                              style: SwissTheme.display(
                                size: 13.5,
                                weight: FontWeight.w800,
                                color: SwissColors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CampusTrade',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwissTheme.display(
                                    size: 14,
                                    weight: FontWeight.w800,
                                    color: SwissColors.adminTextHigh,
                                  ),
                                ),
                                Text(
                                  'KONSOL ADMIN & REKBER',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SwissTheme.mono(
                                    size: 8.5,
                                    color: SwissColors.adminTextLow,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (isDrawer)
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      size: 19,
                      color: SwissColors.adminTextHigh,
                    ),
                    tooltip: 'Tutup Menu Navigasi',
                  )
                else
                  Semantics(
                    button: true,
                    toggled: !collapsed,
                    label: collapsed
                        ? 'Perluas bilah navigasi'
                        : 'Ringkas bilah navigasi',
                    child: IconButton(
                      onPressed: () => setState(
                          () => _isSidebarCollapsed = !_isSidebarCollapsed),
                      tooltip: collapsed
                          ? 'Perluas bilah navigasi'
                          : 'Ringkas bilah navigasi',
                      icon: Icon(
                        collapsed
                            ? Icons.keyboard_double_arrow_right
                            : Icons.keyboard_double_arrow_left,
                        size: 20,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Navigation Destinations
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: collapsed ? 8 : 12,
                vertical: 14,
              ),
              children: [
                if (!collapsed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: Text(
                      'OPERASIONAL ONLINE SHOP',
                      style: SwissTheme.mono(
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ),
                _sidebarItem(
                  tab: 'dashboard',
                  icon: Icons.dashboard_outlined,
                  label: 'Ringkasan & Trafik',
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                _sidebarItem(
                  tab: 'orders',
                  icon: Icons.receipt_long_outlined,
                  label: 'Transaksi & Rekber',
                  badgeCount: pendingOrders,
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                _sidebarItem(
                  tab: 'products',
                  icon: Icons.inventory_2_outlined,
                  label: 'Inventaris & QC Barang',
                  badgeCount: pendingProd,
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                _sidebarItem(
                  tab: 'users',
                  icon: Icons.verified_user_outlined,
                  label: 'Verifikasi KTM & User',
                  badgeCount: pendingKtm,
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                _sidebarItem(
                  tab: 'chat',
                  icon: Icons.chat_bubble_outline,
                  label: 'Chat & Dukungan',
                  badgeCount: s.adminUnreadChatCount,
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(color: SwissColors.adminHairline, height: 1),
                ),
                if (!collapsed)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: Text(
                      'LOGISTIK & SISTEM',
                      style: SwissTheme.mono(
                        size: 9.5,
                        weight: FontWeight.w700,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ),
                _sidebarItem(
                  tab: 'cod_spots',
                  icon: Icons.location_on_outlined,
                  label: 'Zona Titik COD Resmi',
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                _sidebarItem(
                  tab: 'settings',
                  icon: Icons.tune_outlined,
                  label: 'Tarif Fee & Ongkir',
                  isDrawer: isDrawer,
                  collapsed: collapsed,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(color: SwissColors.adminHairline, height: 1),
                ),
                _externalLinkItem(
                  icon: Icons.storefront_outlined,
                  label: 'Lihat Katalog Publik',
                  color: SwissColors.adminTextHigh,
                  collapsed: collapsed,
                  onTap: () {
                    if (isDrawer) Navigator.pop(context);
                    s.navigateTo('catalog');
                  },
                ),
                _externalLinkItem(
                  icon: Icons.logout,
                  label: 'Keluar Sesi Admin',
                  color: SwissColors.adminTextRose,
                  collapsed: collapsed,
                  onTap: () {
                    if (isDrawer) Navigator.pop(context);
                    s.logout();
                  },
                ),
              ],
            ),
          ),

          // Active Admin Identity Footer
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: collapsed ? 8 : 14,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: SwissColors.adminPanel,
              border: Border(top: BorderSide(color: SwissColors.adminHairline)),
            ),
            child: collapsed
                ? Center(
                    child: Tooltip(
                      message:
                          '${s.currentUser?.nama ?? 'Admin'} (@${s.currentUser?.username ?? 'admin'})',
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: SwissColors.adminElevated,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: SwissColors.adminControlBorder),
                        ),
                        child: Text(
                          s.currentUser?.initials ?? 'CT',
                          style: SwissTheme.mono(
                            size: 11,
                            weight: FontWeight.w700,
                            color: SwissColors.adminTextIndigo,
                          ),
                        ),
                      ),
                    ),
                  )
                : Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: SwissColors.adminElevated,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: SwissColors.adminControlBorder),
                        ),
                        child: Text(
                          s.currentUser?.initials ?? 'CT',
                          style: SwissTheme.mono(
                            size: 11,
                            weight: FontWeight.w700,
                            color: SwissColors.adminTextIndigo,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.currentUser?.nama ??
                                  'Tim Verifikator CampusTrade',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SwissTheme.sans(
                                size: 12,
                                weight: FontWeight.w700,
                                color: SwissColors.adminTextHigh,
                              ),
                            ),
                            Text(
                              '@${s.currentUser?.username ?? 'admin'} • AKTIF',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SwissTheme.mono(
                                size: 9.5,
                                color: SwissColors.adminTextEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem({
    required String tab,
    required IconData icon,
    required String label,
    int badgeCount = 0,
    required bool isDrawer,
    required bool collapsed,
  }) {
    final bool active = widget.appState.currentAdminTab == tab;

    Widget rowContent = Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 0 : 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: active ? SwissColors.adminElevated : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active ? SwissColors.adminTextIndigo : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisAlignment:
            collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          if (active && !collapsed) ...[
            Container(
              width: 3,
              height: 18,
              decoration: BoxDecoration(
                color: SwissColors.adminTextIndigo,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Badge(
            isLabelVisible: collapsed && badgeCount > 0,
            backgroundColor: SwissColors.adminPrimaryBtn,
            label: Text(
              '$badgeCount',
              style: const TextStyle(fontSize: 9, color: Colors.white),
            ),
            child: Icon(
              icon,
              size: 19,
              color: active
                  ? SwissColors.adminTextIndigo
                  : SwissColors.adminTextLow,
            ),
          ),
          if (!collapsed) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SwissTheme.sans(
                  size: 12,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active
                      ? SwissColors.adminTextHigh
                      : SwissColors.adminTextLow,
                ),
              ),
            ),
            if (badgeCount > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: active
                      ? SwissColors.adminPrimaryBtn
                      : SwissColors.adminVoid,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: SwissColors.adminHairline),
                ),
                child: Text(
                  '$badgeCount',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.white,
                  ),
                ),
              ),
          ],
        ],
      ),
    );

    if (collapsed) {
      rowContent = Tooltip(message: label, child: rowContent);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: () {
            widget.appState.setAdminTab(tab);
            if (isDrawer) Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(10),
          child: rowContent,
        ),
      ),
    );
  }

  Widget _externalLinkItem({
    required IconData icon,
    required String label,
    required Color color,
    required bool collapsed,
    required VoidCallback onTap,
  }) {
    Widget child = Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 0 : 12,
        vertical: 10,
      ),
      child: Row(
        mainAxisAlignment:
            collapsed ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: color),
          if (!collapsed) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: SwissTheme.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (collapsed) {
      child = Tooltip(message: label, child: child);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: child,
      ),
    );
  }

  Widget _buildAdminNavbar(bool isDesktop) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 12, vertical: 8),
      decoration: const BoxDecoration(
        color: SwissColors.adminPanel,
        border: Border(bottom: BorderSide(color: SwissColors.adminHairline)),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            OutlinedButton.icon(
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
              icon: const Icon(Icons.menu, size: 18),
              label: Text(
                'Menu',
                style: SwissTheme.sans(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: SwissColors.adminTextHigh,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentTabLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SwissTheme.display(
                    size: isDesktop ? 16 : 14.5,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                if (isDesktop)
                  Text(
                    _currentTabSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextLow,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () => widget.appState.navigateTo('catalog'),
            icon: const Icon(Icons.storefront_outlined, size: 16),
            label: Text(
              isDesktop ? 'Buka Katalog Toko' : 'Toko',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w700,
                color: SwissColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileQuickTabsBar() {
    final s = widget.appState;
    final List<Map<String, dynamic>> tabs = [
      {'id': 'dashboard', 'label': 'Ringkasan', 'badge': 0},
      {'id': 'orders', 'label': 'Rekber', 'badge': s.countPendingOrders},
      {'id': 'products', 'label': 'QC Barang', 'badge': s.countPendingProducts},
      {'id': 'users', 'label': 'Validasi KTM', 'badge': s.countPendingUsers},
      {'id': 'chat', 'label': 'Chat', 'badge': s.adminUnreadChatCount},
      {'id': 'cod_spots', 'label': 'Titik COD', 'badge': 0},
      {'id': 'settings', 'label': 'Tarif & Bank', 'badge': 0},
    ];

    return Container(
      width: double.infinity,
      color: SwissColors.adminPanel,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((t) {
            final bool active = s.currentAdminTab == t['id'];
            final int badge = t['badge'] as int;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => s.setAdminTab(t['id'] as String),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: active
                        ? SwissColors.adminPrimaryBtn
                        : SwissColors.adminElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active
                          ? SwissColors.adminTextIndigo
                          : SwissColors.adminControlBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        t['label'] as String,
                        style: SwissTheme.sans(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: SwissColors.white,
                        ),
                      ),
                      if (badge > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '$badge',
                            style: SwissTheme.mono(
                              size: 9.5,
                              weight: FontWeight.w700,
                              color: SwissColors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFlashBanner(bool isDesktop) {
    final s = widget.appState;
    if (s.flashSuccess == null &&
        s.flashWarning == null &&
        s.flashError == null) {
      return const SizedBox.shrink();
    }
    final String msg =
        s.flashSuccess ?? s.flashWarning ?? s.flashError ?? '';
    final Color bg = s.flashSuccess != null
        ? const Color(0xFF065F46)
        : s.flashWarning != null
            ? const Color(0xFF78350F)
            : const Color(0xFF881337);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 24 : 16,
        12,
        isDesktop ? 24 : 16,
        0,
      ),
      padding: const EdgeInsets.only(left: 14, right: 6, top: 4, bottom: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              msg,
              style: SwissTheme.sans(
                size: 12,
                weight: FontWeight.w600,
                color: SwissColors.white,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tutup pemberitahuan',
            onPressed: () {
              s.clearFlash('success');
              s.clearFlash('warning');
              s.clearFlash('error');
            },
            icon: const Icon(Icons.close, size: 18, color: SwissColors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveTabContent(double width) {
    switch (widget.appState.currentAdminTab) {
      case 'orders':
        return _AdminOrdersView(appState: widget.appState, width: width);
      case 'products':
        return _AdminProductsView(appState: widget.appState, width: width);
      case 'users':
        return _AdminUsersView(appState: widget.appState, width: width);
      case 'chat':
        return SizedBox(
          height: 620,
          child: ChatInboxView(
            appState: widget.appState,
            isAdminMode: true,
          ),
        );
      case 'cod_spots':
        return _AdminCodSpotsView(appState: widget.appState, width: width);
      case 'settings':
        return _AdminSettingsView(appState: widget.appState, width: width);
      default:
        return _AdminDashboardView(appState: widget.appState, width: width);
    }
  }
}

/// ============================================================================
/// TAB 1: DASHBOARD OPERASIONAL ONLINE SHOP & REKBER
/// ============================================================================
class _AdminDashboardView extends StatelessWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminDashboardView({required this.appState, required this.width});

  @override
  Widget build(BuildContext context) {
    final int pendingOrders = appState.countPendingOrders;
    final int pendingProducts = appState.countPendingProducts;
    final int pendingKtm = appState.countPendingUsers;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool isWide = (width / textScale) >= 760;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'PUSAT KENDALI OPERASIONAL',
          title: 'Ringkasan Rekber, QC & Trafik Toko',
          subtitle:
              'Pantau saldo escrow tertahan, antrean kurasi barang kos, dan metrik kunjungan nyata.',
        ),
        const SizedBox(height: 16),

        // 1. Operational Priority Queue Card
        if (pendingOrders > 0 || pendingProducts > 0 || pendingKtm > 0) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: SwissColors.adminPanel,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SwissColors.adminTextAmber),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ANTREAN TINDAKAN PRIORITAS ADMIN',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextAmber,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Terdapat transaksi checkout atau pengajuan baru yang membutuhkan keputusan verifikator:',
                  style: SwissTheme.sans(
                    size: 12,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                const SizedBox(height: 14),
                _SymmetricActions(
                  children: [
                    if (pendingOrders > 0)
                      ElevatedButton.icon(
                        onPressed: () => appState.setAdminTab('orders'),
                        icon: const Icon(Icons.receipt_long_outlined, size: 17),
                        label: Text('Proses $pendingOrders Pesanan Rekber'),
                      ),
                    if (pendingProducts > 0)
                      OutlinedButton.icon(
                        onPressed: () {
                          appState.adminProductStatusFilter = 'pending';
                          appState.setAdminTab('products');
                        },
                        icon: const Icon(Icons.inventory_2_outlined, size: 17),
                        label: Text('Inspeksi $pendingProducts Barang QC'),
                      ),
                    if (pendingKtm > 0)
                      OutlinedButton.icon(
                        onPressed: () {
                          appState.adminUserStatusFilter = 'pending';
                          appState.setAdminTab('users');
                        },
                        icon:
                            const Icon(Icons.verified_user_outlined, size: 17),
                        label: Text('Validasi $pendingKtm Berkas KTM'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2. Real E-Commerce & Rekber KPI Cards
        SwissResponsiveGrid(
          crossAxisCount: (width / textScale) >= 920
              ? 4
              : (width / textScale) >= 520
                  ? 2
                  : 1,
          spacing: 16,
          runSpacing: 16,
          children: [
            _kpiCard(
              title: 'PESANAN & REKBER',
              badge: '${appState.orders.length} TOTAL',
              badgeColor: SwissColors.adminTextIndigo,
              mainValue: '${appState.countScheduledOrders} Dijadwalkan',
              subValue:
                  '$pendingOrders menunggu verifikasi • ${appState.countCompletedOrders} selesai',
              onTap: () => appState.setAdminTab('orders'),
            ),
            _kpiCard(
              title: 'SALDO ESCROW REKBER',
              badge: 'TERCATAT',
              badgeColor: SwissColors.adminTextEmerald,
              mainValue: SwissTheme.formatRupiah(appState.escrowHeldAmount),
              mainColor: SwissColors.adminTextEmerald,
              subValue:
                  'Fee selesai: ${SwissTheme.formatRupiah(appState.realizedAdminFeeRevenue)}',
              onTap: () => appState.setAdminTab('orders'),
            ),
            _kpiCard(
              title: 'UNIT KATALOG TOKO',
              badge: 'KELOLA QC',
              badgeColor: SwissColors.adminTextIndigo,
              mainValue: '${appState.countApprovedProducts} Tayang',
              subValue:
                  '$pendingProducts antrean QC • Valuasi ${SwissTheme.formatRupiah(appState.totalValuation)}',
              subColor: pendingProducts > 0
                  ? SwissColors.adminTextAmber
                  : SwissColors.adminTextLow,
              onTap: () => appState.setAdminTab('products'),
            ),
            _kpiCard(
              title: 'AKUN & KUNJUNGAN',
              badge: '${appState.todayVisits} HARI INI',
              badgeColor: SwissColors.adminAccentCyan,
              mainValue: '${appState.countApprovedUsers} Terverifikasi',
              subValue:
                  '$pendingKtm antrean KTM • ${appState.totalVisits} log kunjungan',
              onTap: () => appState.setAdminTab('users'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 3. Recent Orders Queue & Recent Product Listings
        isWide
            ? SwissEqualHeightRow(
                children: [
                  _buildRecentOrdersCard(context, stretchFooter: true),
                  _buildRecentListingsCard(context, stretchFooter: true),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRecentOrdersCard(context, stretchFooter: false),
                  const SizedBox(height: 16),
                  _buildRecentListingsCard(context, stretchFooter: false),
                ],
              ),
        const SizedBox(height: 16),

        // 4. Question-Driven Analytics Charts
        isWide
            ? SwissEqualHeightRow(
                children: [
                  _buildWeeklyChartCard(stretchFooter: true),
                  _buildCategoryDonutCard(stretchFooter: true),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildWeeklyChartCard(stretchFooter: false),
                  const SizedBox(height: 16),
                  _buildCategoryDonutCard(stretchFooter: false),
                ],
              ),
        const SizedBox(height: 16),

        // 5. COD Spot Distribution
        _buildCodDistributionCard(isWide),
      ],
    );
  }

  Widget _kpiCard({
    required String title,
    required String badge,
    required Color badgeColor,
    required String mainValue,
    Color mainColor = SwissColors.adminTextHigh,
    required String subValue,
    Color subColor = SwissColors.adminTextLow,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: SwissColors.adminPanel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SwissColors.adminHairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SwissSplitHeader(
              spacing: 6,
              runSpacing: 6,
              title: Text(
                title,
                style: SwissTheme.mono(
                  size: 10,
                  weight: FontWeight.w700,
                  color: SwissColors.adminTextLow,
                ),
              ),
              trailing: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                decoration: BoxDecoration(
                  color: SwissColors.adminElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: SwissColors.adminHairline),
                ),
                child: Text(
                  badge,
                  style: SwissTheme.mono(
                    size: 9.5,
                    weight: FontWeight.w700,
                    color: badgeColor,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mainValue,
                    style: SwissTheme.display(size: 20, color: mainColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subValue,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SwissTheme.sans(size: 11, color: subColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrdersCard(
    BuildContext context, {
    required bool stretchFooter,
  }) {
    final recentOrders = appState.orders.take(4).toList();

    return Container(
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
            child: SwissSplitHeader(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ALUR CHECKOUT MASUK',
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextIndigo,
                    ),
                  ),
                  Text(
                    'Pesanan & Rekber Terbaru',
                    style: SwissTheme.display(
                      size: 15,
                      color: SwissColors.adminTextHigh,
                    ),
                  ),
                ],
              ),
              trailing: TextButton(
                onPressed: () => appState.setAdminTab('orders'),
                child: Text(
                  'Kelola Semua',
                  style: SwissTheme.sans(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextIndigo,
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: SwissColors.adminHairline),
          if (recentOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Belum ada transaksi checkout masuk.',
                style: SwissTheme.sans(
                  size: 12,
                  color: SwissColors.adminTextLow,
                ),
              ),
            )
          else
            ...recentOrders.map((order) {
              final prod = appState.findProductById(order.productId);
              final String prodTitle =
                  prod?.namaBarang ?? 'Barang #${order.productId}';
              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AdminOrderProcessPage(
                        appState: appState,
                        orderId: order.id,
                      ),
                    ),
                  );
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 68),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: SwissColors.adminHairline),
                    ),
                  ),
                  child: Row(
                    children: [
                      ProductImageBox(
                        imageUrl: prod?.foto ?? '',
                        productName: prodTitle,
                        category: prod?.kategori ?? 'Inventaris Kos',
                        width: 44,
                        height: 44,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${order.kodeInvoice} • $prodTitle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SwissTheme.sans(
                                size: 12,
                                weight: FontWeight.w700,
                                color: SwissColors.adminTextHigh,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${order.namaPenerima} • ${order.statusLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SwissTheme.mono(
                                size: 10,
                                color: SwissColors.adminTextLow,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        SwissTheme.formatRupiah(order.totalBayar),
                        style: SwissTheme.mono(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: SwissColors.adminTextEmerald,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          if (stretchFooter) const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            color: SwissColors.adminVoid,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Total ${appState.orders.length} transaksi • Escrow ${SwissTheme.formatRupiah(appState.escrowHeldAmount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextLow,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${appState.countPendingOrders} Antrean',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextIndigo,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentListingsCard(
    BuildContext context, {
    required bool stretchFooter,
  }) {
    final recent = appState.products.take(4).toList();
    return Container(
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 12),
            child: SwissSplitHeader(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PASOKAN INVENTARIS',
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextIndigo,
                    ),
                  ),
                  Text(
                    'Unit Barang Terbaru',
                    style: SwissTheme.display(
                      size: 15,
                      color: SwissColors.adminTextHigh,
                    ),
                  ),
                ],
              ),
              trailing: TextButton(
                onPressed: () => appState.setAdminTab('products'),
                child: Text(
                  'Buka Katalog QC',
                  style: SwissTheme.sans(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextIndigo,
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1, color: SwissColors.adminHairline),
          ...recent.map((item) {
            return InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AdminProductEditorPage(
                      appState: appState,
                      product: item,
                    ),
                  ),
                );
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 68),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: SwissColors.adminHairline),
                  ),
                ),
                child: Row(
                  children: [
                    ProductImageBox(
                      imageUrl: item.foto,
                      productName: item.namaBarang,
                      category: item.kategori,
                      width: 44,
                      height: 44,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.namaBarang,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.sans(
                              size: 12,
                              weight: FontWeight.w700,
                              color: SwissColors.adminTextHigh,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.namaPenjual} • ${SwissTheme.formatRupiah(item.harga)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.mono(
                              size: 10,
                              color: SwissColors.adminTextLow,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _statusBadge(item.statusVerifikasi),
                  ],
                ),
              ),
            );
          }),
          if (stretchFooter) const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            color: SwissColors.adminVoid,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Total ${appState.countAllProducts} unit • ${appState.countApprovedProducts} tayang aktif',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextLow,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${appState.countPendingProducts} Antrean QC',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextEmerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChartCard({required bool stretchFooter}) {
    final series = appState.weeklyVisitSeries;
    final int sevenDayTotal = series.fold(0, (acc, e) => acc + e.value);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LOG KUNJUNGAN TERCATAT',
            style: SwissTheme.mono(size: 10, color: SwissColors.adminTextLow),
          ),
          const SizedBox(height: 3),
          Text(
            'Berapa kunjungan halaman tercatat dalam 7 hari terakhir?',
            style: SwissTheme.display(
              size: 15,
              color: SwissColors.adminTextHigh,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 176,
            width: double.infinity,
            child: CustomPaint(
              painter: _WeeklyLineChartPainter(series: series),
            ),
          ),
          if (stretchFooter) const Spacer() else const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  '7 Hari Terakhir: $sevenDayTotal kunjungan',
                  style: SwissTheme.mono(
                    size: 10,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                Text(
                  'Hari Ini: ${appState.todayVisits} kunjungan',
                  style: SwissTheme.mono(
                    size: 10,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextIndigo,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDonutCard({required bool stretchFooter}) {
    final series = appState.categoryChartSeries;
    const List<Color> palette = [
      SwissColors.adminTextIndigo,
      SwissColors.adminTextEmerald,
      SwissColors.adminTextAmber,
      SwissColors.adminTextRose,
      SwissColors.adminAccentCyan,
      SwissColors.adminTextLow,
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KOMPOSISI PASOKAN BARANG',
            style: SwissTheme.mono(size: 10, color: SwissColors.adminTextLow),
          ),
          const SizedBox(height: 3),
          Text(
            'Kategori barang kos mana yang paling banyak dipasok?',
            style: SwissTheme.display(
              size: 15,
              color: SwissColors.adminTextHigh,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 176,
            width: double.infinity,
            child: CustomPaint(
              painter: _CategoryDonutPainter(
                values: series.map((e) => e.value).toList(),
                colors: palette,
              ),
            ),
          ),
          if (stretchFooter) const Spacer() else const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 6,
              children: List.generate(series.length, (i) {
                final e = series[i];
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: palette[i % palette.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${e.key} (${e.value})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SwissTheme.mono(
                          size: 9.5,
                          color: SwissColors.adminTextHigh,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodDistributionCard(bool isWide) {
    final dist = appState.codSpotDistribution;
    final int totalApproved = appState.countApprovedProducts;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwissSplitHeader(
            spacing: 8,
            runSpacing: 4,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DISTRIBUSI ZONA SERAH TERIMA',
                  style: SwissTheme.mono(
                    size: 10,
                    color: SwissColors.adminTextLow,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Titik COD mana yang paling sering dipilih penjual?',
                  style: SwissTheme.display(
                    size: 15,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
              ],
            ),
            trailing: TextButton(
              onPressed: () => appState.setAdminTab('cod_spots'),
              child: Text(
                'Atur Zona COD',
                style: SwissTheme.sans(
                  size: 12,
                  weight: FontWeight.w700,
                  color: SwissColors.adminTextIndigo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SwissResponsiveGrid(
            crossAxisCount: isWide ? 2 : 1,
            spacing: 16,
            runSpacing: 12,
            children: dist.entries.map((entry) {
              final int pct = totalApproved > 0
                  ? ((entry.value / totalApproved) * 100).round()
                  : 0;
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SwissColors.adminVoid,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: SwissColors.adminTextHigh,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${entry.value} unit ($pct%)',
                          style: SwissTheme.mono(
                            size: 10,
                            color: SwissColors.adminTextLow,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (pct / 100.0).clamp(0.0, 1.0),
                        backgroundColor: SwissColors.adminElevated,
                        color: SwissColors.adminTextIndigo,
                        minHeight: 7,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// ============================================================================
/// TAB 2: TRANSAKSI CHECKOUT & MANAJEMEN REKBER (ESCROW)
/// ============================================================================
class _AdminOrdersView extends StatefulWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminOrdersView({required this.appState, required this.width});

  @override
  State<_AdminOrdersView> createState() => _AdminOrdersViewState();
}

class _AdminOrdersViewState extends State<_AdminOrdersView> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.appState.adminOrderSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final List<OrderModel> orders = s.filteredAdminOrders;
    final List<Map<String, String>> filters = [
      {'label': 'Semua (${s.orders.length})', 'val': 'all'},
      {'label': 'Menunggu Bayar', 'val': 'menunggu_pembayaran'},
      {'label': 'Verifikasi Admin', 'val': 'verifikasi_admin'},
      {'label': 'Diajukan COD', 'val': 'diajukan'},
      {'label': 'Dijadwalkan', 'val': 'dijadwalkan'},
      {'label': 'Selesai', 'val': 'selesai'},
      {'label': 'Dibatalkan', 'val': 'dibatalkan'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'KELOLA TRANSAKSI CHECKOUT & REKBER',
          title: 'Audit Pembayaran & Penjadwalan Serah Terima',
          subtitle:
              'Dana Ditahan Rekber: ${SwissTheme.formatRupiah(s.escrowHeldAmount)} • Pendapatan Fee Selesai: ${SwissTheme.formatRupiah(s.realizedAdminFeeRevenue)}',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SwissColors.adminPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SwissColors.adminHairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchCtrl,
                onChanged: (v) {
                  setState(() => s.adminOrderSearch = v);
                },
                style: SwissTheme.sans(
                  size: 12.5,
                  color: SwissColors.adminTextHigh,
                ),
                decoration: InputDecoration(
                  hintText:
                      'Cari nomor invoice, nama penerima, titik COD, atau nama barang...',
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: SwissColors.adminTextLow,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Bersihkan pencarian',
                          icon: const Icon(Icons.close, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => s.adminOrderSearch = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              _FilterBar(
                children: filters.map((f) {
                  return _filterTabButton(
                    label: f['label']!,
                    active: s.adminOrderStatusFilter == f['val'],
                    onTap: () =>
                        setState(() => s.adminOrderStatusFilter = f['val']!),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (orders.isEmpty)
          _buildDarkEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'Tidak Ada Pesanan pada Filter Ini',
            subtitle:
                'Ubah kata kunci pencarian atau tampilkan semua status untuk memeriksa seluruh riwayat transaksi Rekber.',
            onReset: (s.adminOrderSearch.isNotEmpty ||
                    s.adminOrderStatusFilter != 'all')
                ? () {
                    _searchCtrl.clear();
                    setState(() {
                      s.adminOrderSearch = '';
                      s.adminOrderStatusFilter = 'all';
                    });
                  }
                : null,
          )
        else
          ...orders.map((order) => _buildAdminOrderCard(context, order)),
      ],
    );
  }

  Widget _buildAdminOrderCard(BuildContext context, OrderModel order) {
    final s = widget.appState;
    final ProductModel? prod = s.findProductById(order.productId);
    final String prodName = prod?.namaBarang ?? 'Barang #${order.productId}';
    final String sellerName = prod?.namaPenjual ?? 'Mahasiswa';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwissSplitHeader(
            title: Wrap(
              spacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  order.kodeInvoice,
                  style: SwissTheme.mono(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                Text(
                  SwissTheme.formatRupiah(order.totalBayar),
                  style: SwissTheme.display(
                    size: 15,
                    weight: FontWeight.w900,
                    color: SwissColors.adminTextEmerald,
                  ),
                ),
              ],
            ),
            trailing: _orderStatusBadge(order),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ProductImageBox(
                imageUrl: prod?.foto ?? '',
                productName: prodName,
                category: prod?.kategori ?? 'Inventaris Kos',
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prodName,
                      style: SwissTheme.display(
                        size: 14,
                        color: SwissColors.adminTextHigh,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pembeli: ${order.namaPenerima} (${order.kontakPenerima}) • Penjual: $sellerName',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${order.deliveryMethodLabel}: ${order.metodePenyerahan == 'antar_admin' ? (order.alamatAntar ?? '-') : order.titikCod} (${order.jadwalSerahTerima})',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                  'Metode: ${order.paymentMethodLabel}',
                  style: SwissTheme.mono(
                    size: 10.5,
                    color: SwissColors.adminAccentCyan,
                  ),
                ),
                Text(
                  'Ref Bayar: ${(order.buktiPembayaranRef?.isNotEmpty ?? false) ? order.buktiPembayaranRef : 'Belum ada'}',
                  style: SwissTheme.mono(
                    size: 10.5,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                Text(
                  'Cair Penjual: ${SwissTheme.formatRupiah(order.hargaBarang)} • Fee Rekber: ${SwissTheme.formatRupiah(order.feeAdmin)}',
                  style: SwissTheme.mono(
                    size: 10.5,
                    color: SwissColors.adminTextEmerald,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _SymmetricActions(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AdminOrderProcessPage(
                        appState: s,
                        orderId: order.id,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.fact_check_outlined, size: 17),
                label: const Text('Audit & Detail Rekber'),
              ),
              if (order.status == 'menunggu_pembayaran' ||
                  order.status == 'diajukan' ||
                  order.status == 'verifikasi_admin')
                ElevatedButton.icon(
                  onPressed: () =>
                      s.updateOrderStatus(order.id, 'dijadwalkan'),
                  icon: const Icon(Icons.event_available, size: 17),
                  label: const Text('Verifikasi & Jadwalkan'),
                ),
              if (order.status == 'dijadwalkan')
                ElevatedButton.icon(
                  onPressed: () => s.updateOrderStatus(order.id, 'selesai'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwissColors.verifiedEmerald,
                  ),
                  icon: const Icon(Icons.task_alt, size: 17),
                  label: const Text('Selesaikan & Cairkan Rekber'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ============================================================================
/// TAB 3: INVENTARIS & KURASI FISIK (QC) BARANG
/// ============================================================================
class _AdminProductsView extends StatefulWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminProductsView({required this.appState, required this.width});

  @override
  State<_AdminProductsView> createState() => _AdminProductsViewState();
}

class _AdminProductsViewState extends State<_AdminProductsView> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: widget.appState.adminProductSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteProduct(ProductModel prod) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: SwissTheme.darkAdminTheme,
        child: AlertDialog(
          backgroundColor: SwissColors.adminPanel,
          title: Text(
            'Hapus Barang #${prod.id}?',
            style: SwissTheme.display(size: 16, color: SwissColors.adminTextHigh),
          ),
          content: Text(
            'Unit "${prod.namaBarang}" akan dihapus permanen dari katalog.',
            style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextLow),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.dangerRose,
              ),
              child: const Text('Ya, Hapus Barang'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      widget.appState.deleteProduct(prod.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final list = s.filteredAdminProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'KONTROL KATALOG & QUALITY CONTROL',
          title: 'Kurasi Fisik & Manajemen Unit Barang',
          subtitle:
              'Periksa kelayakan barang kos sebelum tayang ke katalog publik.',
          trailing: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SellProductScreen(appState: s),
                ),
              );
            },
            icon: const Icon(Icons.add, size: 17),
            label: const Text('Tambah Barang Resmi'),
          ),
        ),
        const SizedBox(height: 16),

        // Filter & Search Panel
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SwissColors.adminPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SwissColors.adminHairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwissFormRow(
                first: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => s.adminProductSearch = v),
                  style: SwissTheme.sans(
                    size: 12.5,
                    color: SwissColors.adminTextHigh,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'Cari nama barang, penjual, NIM, atau lokasi kos...',
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 18,
                      color: SwissColors.adminTextLow,
                    ),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Bersihkan pencarian',
                            icon: const Icon(Icons.close, size: 17),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => s.adminProductSearch = '');
                            },
                          )
                        : null,
                  ),
                ),
                second: DropdownButtonFormField<String>(
                  initialValue: s.adminProductCategoryFilter,
                  dropdownColor: SwissColors.adminPanel,
                  isExpanded: true,
                  style: SwissTheme.sans(
                    size: 12.5,
                    color: SwissColors.adminTextHigh,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Semua Kategori')),
                    DropdownMenuItem(
                        value: 'Perabotan', child: Text('Perabotan Kos')),
                    DropdownMenuItem(
                        value: 'Elektronik', child: Text('Elektronik Kos')),
                    DropdownMenuItem(
                        value: 'Gadget', child: Text('Gadget & Komputer')),
                    DropdownMenuItem(
                        value: 'Buku', child: Text('Buku & Modul Kuliah')),
                    DropdownMenuItem(
                        value: 'Masak', child: Text('Peralatan Masak')),
                    DropdownMenuItem(
                        value: 'Kendaraan',
                        child: Text('Kendaraan & Aksesoris')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => s.adminProductCategoryFilter = v);
                    }
                  },
                ),
              ),
              const SizedBox(height: 12),
              _FilterBar(
                children: [
                  _filterTabButton(
                    label: 'Semua (${s.countAllProducts})',
                    active: s.adminProductStatusFilter == 'all',
                    onTap: () =>
                        setState(() => s.adminProductStatusFilter = 'all'),
                  ),
                  _filterTabButton(
                    label: 'Antrean QC (${s.countPendingProducts})',
                    active: s.adminProductStatusFilter == 'pending',
                    onTap: () =>
                        setState(() => s.adminProductStatusFilter = 'pending'),
                  ),
                  _filterTabButton(
                    label: 'Tayang (${s.countApprovedProducts})',
                    active: s.adminProductStatusFilter == 'approved',
                    onTap: () =>
                        setState(() => s.adminProductStatusFilter = 'approved'),
                  ),
                  _filterTabButton(
                    label: 'Ditolak (${s.countRejectedProducts})',
                    active: s.adminProductStatusFilter == 'rejected',
                    onTap: () =>
                        setState(() => s.adminProductStatusFilter = 'rejected'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (list.isEmpty)
          _buildDarkEmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Tidak Ada Barang yang Cocok',
            subtitle:
                'Reset pencarian atau filter status untuk melihat unit inventaris lainnya.',
            onReset: () {
              _searchCtrl.clear();
              setState(() {
                s.adminProductSearch = '';
                s.adminProductCategoryFilter = 'all';
                s.adminProductStatusFilter = 'all';
              });
            },
          )
        else
          ...list.map((prod) => _buildProductRowCard(context, prod)),
      ],
    );
  }

  Widget _buildProductRowCard(BuildContext context, ProductModel prod) {
    final s = widget.appState;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImageBox(
                imageUrl: prod.foto,
                productName: prod.namaBarang,
                category: prod.kategori,
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(10),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwissSplitHeader(
                      title: Text(
                        'ID #${prod.id} • ${prod.kategori.toUpperCase()}',
                        style: SwissTheme.mono(
                          size: 10,
                          color: SwissColors.adminTextIndigo,
                        ),
                      ),
                      trailing: Wrap(
                        spacing: 6,
                        children: [
                          _statusBadge(prod.statusVerifikasi),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: SwissColors.adminElevated,
                              borderRadius: BorderRadius.circular(4),
                              border:
                                  Border.all(color: SwissColors.adminHairline),
                            ),
                            child: Text(
                              prod.terjual ? 'TERPESAN' : 'TERSEDIA',
                              style: SwissTheme.mono(
                                size: 9.5,
                                weight: FontWeight.w700,
                                color: prod.terjual
                                    ? SwissColors.adminTextAmber
                                    : SwissColors.adminTextEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prod.namaBarang,
                      style: SwissTheme.display(
                        size: 14.5,
                        color: SwissColors.adminTextHigh,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Penjual: ${prod.namaPenjual} (NIM: ${prod.nimPenjual}) • Kos: ${prod.lokasiKos}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Harga: ${SwissTheme.formatRupiah(prod.harga)}',
                          style: SwissTheme.mono(
                            size: 11.5,
                            weight: FontWeight.w700,
                            color: SwissColors.adminTextHigh,
                          ),
                        ),
                        Text(
                          'Fee Rekber: ${SwissTheme.formatRupiah(prod.biayaVerifikasi)}',
                          style: SwissTheme.mono(
                            size: 11,
                            color: SwissColors.adminTextEmerald,
                          ),
                        ),
                        Text(
                          'COD: ${prod.titikCod}',
                          style: SwissTheme.sans(
                            size: 11.5,
                            color: SwissColors.adminTextLow,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Laporan QC: ${prod.catatanQcAdmin}',
              style: SwissTheme.sans(
                size: 11.5,
                color: SwissColors.adminTextLow,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SymmetricActions(
            children: [
              if (prod.statusVerifikasi != 'approved')
                ElevatedButton.icon(
                  onPressed: () => s.approveProduct(prod.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwissColors.verifiedEmerald,
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  label: const Text('Setujui Tayang'),
                ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AdminProductEditorPage(
                        appState: s,
                        product: prod,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_note, size: 18),
                label: const Text('Inspeksi QC & Edit'),
              ),
              OutlinedButton.icon(
                onPressed: () => _confirmDeleteProduct(prod),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SwissColors.adminTextRose,
                  side: const BorderSide(color: SwissColors.adminTextRose),
                ),
                icon: const Icon(Icons.delete_outline, size: 17),
                label: const Text('Hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ============================================================================
/// TAB 4: VERIFIKASI IDENTITAS KTM & MANAJEMEN AKUN PENGGUNA
/// ============================================================================
class _AdminUsersView extends StatefulWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminUsersView({required this.appState, required this.width});

  @override
  State<_AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<_AdminUsersView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.appState.adminUserSearch;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteUser(UserModel u) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: SwissTheme.darkAdminTheme,
        child: AlertDialog(
          backgroundColor: SwissColors.adminPanel,
          title: Text(
            'Hapus Akun @${u.username}?',
            style: SwissTheme.display(size: 16, color: SwissColors.adminTextHigh),
          ),
          content: Text(
            'Data akun ${u.nama} (NIM: ${u.nim}) akan dihapus dari sistem.',
            style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextLow),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.dangerRose,
              ),
              child: const Text('Ya, Hapus Akun'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      widget.appState.adminDeleteUser(u.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final users = s.filteredAdminUsers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'VERIFIKASI CIVITAS AKADEMIKA',
          title: 'Validasi KTM & Manajemen Akun',
          subtitle:
              'Validasi kartu identitas mahasiswa untuk mengaktifkan hak pasang iklan.',
          trailing: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AdminUserFormPage(appState: s),
                ),
              );
            },
            icon: const Icon(Icons.person_add_outlined, size: 17),
            label: const Text('Tambah Akun Baru'),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SwissColors.adminPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SwissColors.adminHairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => s.adminUserSearch = v),
                style: SwissTheme.sans(
                  size: 12.5,
                  color: SwissColors.adminTextHigh,
                ),
                decoration: InputDecoration(
                  hintText:
                      'Cari nama mahasiswa, username, NIM, jurusan, atau WhatsApp...',
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: SwissColors.adminTextLow,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Bersihkan pencarian',
                          icon: const Icon(Icons.close, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => s.adminUserSearch = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              _FilterBar(
                children: [
                  _filterTabButton(
                    label: 'Semua (${s.countAllUsers})',
                    active: s.adminUserStatusFilter == 'all',
                    onTap: () =>
                        setState(() => s.adminUserStatusFilter = 'all'),
                  ),
                  _filterTabButton(
                    label: 'Antrean KTM (${s.countPendingUsers})',
                    active: s.adminUserStatusFilter == 'pending',
                    onTap: () =>
                        setState(() => s.adminUserStatusFilter = 'pending'),
                  ),
                  _filterTabButton(
                    label: 'Terverifikasi (${s.countApprovedUsers})',
                    active: s.adminUserStatusFilter == 'approved',
                    onTap: () =>
                        setState(() => s.adminUserStatusFilter = 'approved'),
                  ),
                  _filterTabButton(
                    label: 'Ditolak (${s.countRejectedUsers})',
                    active: s.adminUserStatusFilter == 'rejected',
                    onTap: () =>
                        setState(() => s.adminUserStatusFilter = 'rejected'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (users.isEmpty)
          _buildDarkEmptyState(
            icon: Icons.people_outline,
            title: 'Tidak Ada Pengguna pada Filter Ini',
            subtitle:
                'Reset pencarian atau filter status KTM untuk menampilkan seluruh akun terdaftar.',
            onReset: () {
              _searchCtrl.clear();
              setState(() {
                s.adminUserSearch = '';
                s.adminUserStatusFilter = 'all';
              });
            },
          )
        else
          ...users.map((u) => _buildUserCard(context, u)),
      ],
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel u) {
    final s = widget.appState;
    final bool isAdminAcc = u.role == 'admin';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SwissColors.adminElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: SwissColors.adminControlBorder),
                ),
                child: Text(
                  u.initials,
                  style: SwissTheme.mono(
                    size: 13,
                    weight: FontWeight.w700,
                    color: SwissColors.adminTextIndigo,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwissSplitHeader(
                      title: Text(
                        '@${u.username} • NIM: ${u.nim} • ${u.role.toUpperCase()}',
                        style: SwissTheme.mono(
                          size: 10,
                          color: SwissColors.adminTextIndigo,
                        ),
                      ),
                      trailing: _statusBadge(u.statusVerifikasi),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      u.nama,
                      style: SwissTheme.display(
                        size: 14.5,
                        color: SwissColors.adminTextHigh,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${u.jurusan} • WhatsApp: ${u.whatsapp}',
                      style: SwissTheme.sans(
                        size: 11.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: u.statusVerifikasi == 'rejected'
                  ? const Color(0x26E11D48)
                  : SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              u.statusVerifikasi == 'rejected' &&
                      u.catatanPenolakan != null &&
                      u.catatanPenolakan!.isNotEmpty
                  ? 'Alasan Penolakan KTM: ${u.catatanPenolakan}'
                  : 'Berkas Identitas: ${u.fotoKtm ?? 'terdaftar_sistem'} • Hak Akses: ${u.statusVerifikasi == 'approved' ? 'Beli & Pasang Iklan' : 'Hanya Beli via Rekber'}',
              style: SwissTheme.sans(
                size: 11.5,
                color: u.statusVerifikasi == 'rejected'
                    ? SwissColors.adminTextHigh
                    : SwissColors.adminTextLow,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SymmetricActions(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminKtmInspectionPage(appState: s, user: u),
                    ),
                  );
                },
                icon: const Icon(Icons.badge_outlined, size: 17),
                label: const Text('Inspeksi KTM'),
              ),
              if (u.statusVerifikasi != 'approved')
                ElevatedButton.icon(
                  onPressed: () => s.approveUserKtm(u.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SwissColors.verifiedEmerald,
                  ),
                  icon: const Icon(Icons.verified_outlined, size: 17),
                  label: const Text('Setujui KTM'),
                ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminUserFormPage(appState: s, existingUser: u),
                    ),
                  );
                },
                icon: const Icon(Icons.manage_accounts_outlined, size: 17),
                label: const Text('Edit & Sandi'),
              ),
              if (!isAdminAcc)
                OutlinedButton.icon(
                  onPressed: () => _confirmDeleteUser(u),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SwissColors.adminTextRose,
                    side: const BorderSide(color: SwissColors.adminTextRose),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: const Text('Hapus'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ============================================================================
/// TAB 5: ZONA TITIK TEMU COD RESMI KAMPUS
/// ============================================================================
class _AdminCodSpotsView extends StatefulWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminCodSpotsView({required this.appState, required this.width});

  @override
  State<_AdminCodSpotsView> createState() => _AdminCodSpotsViewState();
}

class _AdminCodSpotsViewState extends State<_AdminCodSpotsView> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl =
        TextEditingController(text: widget.appState.adminCodSpotSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteSpot(CodSpotModel spot) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Theme(
        data: SwissTheme.darkAdminTheme,
        child: AlertDialog(
          backgroundColor: SwissColors.adminPanel,
          title: Text(
            'Hapus Titik COD?',
            style: SwissTheme.display(size: 16, color: SwissColors.adminTextHigh),
          ),
          content: Text(
            'Titik "${spot.namaTitik}" akan dihapus dari daftar pilihan serah terima.',
            style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextLow),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.dangerRose,
              ),
              child: const Text('Ya, Hapus Titik'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      widget.appState.deleteCodSpot(spot.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.appState;
    final spots = s.filteredAdminCodSpots;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'LOGISTIK SERAH TERIMA KAMPUS',
          title: 'Konfigurasi Titik Temu COD Resmi',
          subtitle:
              'Kelola lokasi serah terima aman yang muncul pada formulir jual dan halaman Checkout.',
          trailing: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AdminCodSpotFormPage(appState: s),
                ),
              );
            },
            icon: const Icon(Icons.add_location_alt_outlined, size: 17),
            label: const Text('Tambah Titik COD'),
          ),
        ),
        const SizedBox(height: 16),

        // Interactive Radar Preview + Search
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SwissColors.adminPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SwissColors.adminHairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GeospatialRadarMap(
                codSpots: s.activeCodSpots,
                products: s.filteredCatalogProducts,
                selectedRadiusKm: '2',
                height: 210,
                onSelectProduct: (_) {},
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => s.adminCodSpotSearch = v),
                style: SwissTheme.sans(
                  size: 12.5,
                  color: SwissColors.adminTextHigh,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari nama titik COD, kategori zona, atau patokan...',
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: SwissColors.adminTextLow,
                  ),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Bersihkan pencarian',
                          icon: const Icon(Icons.close, size: 17),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => s.adminCodSpotSearch = '');
                          },
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (spots.isEmpty)
          _buildDarkEmptyState(
            icon: Icons.location_off_outlined,
            title: 'Titik COD Tidak Ditemukan',
            subtitle:
                'Ubah kata kunci pencarian atau tambahkan titik COD resmi baru di area kampus.',
            onReset: s.adminCodSpotSearch.isNotEmpty
                ? () {
                    _searchCtrl.clear();
                    setState(() => s.adminCodSpotSearch = '');
                  }
                : null,
          )
        else
          ...spots.map((spot) {
            final bool isActive = spot.status == 'aktif';
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: SwissColors.adminPanel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SwissColors.adminHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: SwissColors.adminElevated,
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: SwissColors.adminControlBorder),
                        ),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 24,
                          color: isActive
                              ? SwissColors.adminTextEmerald
                              : SwissColors.adminTextAmber,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwissSplitHeader(
                              title: Text(
                                'ZONA #${spot.id} • ${spot.categoryTag}',
                                style: SwissTheme.mono(
                                  size: 10,
                                  color: SwissColors.adminTextIndigo,
                                ),
                              ),
                              trailing: _statusBadge(
                                  isActive ? 'approved' : 'pending'),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              spot.namaTitik,
                              style: SwissTheme.display(
                                size: 14.5,
                                color: SwissColors.adminTextHigh,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              spot.deskripsi,
                              style: SwissTheme.sans(
                                size: 11.5,
                                color: SwissColors.adminTextLow,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: SwissColors.adminVoid,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Koordinat GPS: ${spot.latitude.toStringAsFixed(4)}, ${spot.longitude.toStringAsFixed(4)} • Status Checkout: ${isActive ? 'Tersedia dipilih pembeli' : 'Disembunyikan sementara'}',
                      style: SwissTheme.mono(
                        size: 10.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SymmetricActions(
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => s.toggleCodSpotStatus(spot.id),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isActive
                              ? SwissColors.adminTextEmerald
                              : SwissColors.adminTextAmber,
                          side: BorderSide(
                            color: isActive
                                ? SwissColors.adminTextEmerald
                                : SwissColors.adminTextAmber,
                          ),
                        ),
                        icon: Icon(
                          isActive
                              ? Icons.toggle_on_outlined
                              : Icons.toggle_off_outlined,
                          size: 19,
                        ),
                        label: Text(
                            isActive ? 'Status: AKTIF' : 'Status: NONAKTIF'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AdminCodSpotFormPage(
                                appState: s,
                                existingSpot: spot,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.edit_location_alt_outlined,
                            size: 17),
                        label: const Text('Edit Titik & Peta'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _confirmDeleteSpot(spot),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SwissColors.adminTextRose,
                          side: const BorderSide(
                              color: SwissColors.adminTextRose),
                        ),
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: const Text('Hapus'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

/// ============================================================================
/// TAB 6: TARIF FEE REKBER, ONGKIR KURIR, & REKENING BERSAMA (TERHUBUNG KE CHECKOUT)
/// ============================================================================
class _AdminSettingsView extends StatefulWidget {
  final CampusTradeState appState;
  final double width;

  const _AdminSettingsView({required this.appState, required this.width});

  @override
  State<_AdminSettingsView> createState() => _AdminSettingsViewState();
}

class _AdminSettingsViewState extends State<_AdminSettingsView> {
  late final TextEditingController _feeStandarCtrl;
  late final TextEditingController _feeKecilCtrl;
  late final TextEditingController _feeBesarCtrl;
  late final TextEditingController _ongkirDasarCtrl;
  late final TextEditingController _ongkirKmCtrl;
  late final TextEditingController _handlingBeratCtrl;
  late final TextEditingController _namaBankCtrl;
  late final TextEditingController _nomorRekCtrl;
  late final TextEditingController _atasNamaRekCtrl;
  late final TextEditingController _noWaCtrl;
  late final TextEditingController _bannerCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.appState.platformSettings;
    _feeStandarCtrl =
        TextEditingController(text: p['fee_verifikasi_standar'] ?? '5000');
    _feeKecilCtrl =
        TextEditingController(text: p['fee_verifikasi_kecil'] ?? '3000');
    _feeBesarCtrl =
        TextEditingController(text: p['fee_verifikasi_besar'] ?? '10000');
    _ongkirDasarCtrl =
        TextEditingController(text: p['ongkir_dasar'] ?? '10000');
    _ongkirKmCtrl = TextEditingController(text: p['ongkir_per_km'] ?? '2500');
    _handlingBeratCtrl =
        TextEditingController(text: p['biaya_handling_berat'] ?? '10000');
    _namaBankCtrl =
        TextEditingController(text: p['nama_bank'] ?? 'Bank Nagari / BSI');
    _nomorRekCtrl = TextEditingController(
        text: p['nomor_rekening'] ?? '2100.0210.88888-9');
    _atasNamaRekCtrl = TextEditingController(
        text: p['atas_nama_rekening'] ?? 'Rekber CampusTrade UPI YPTK');
    _noWaCtrl = TextEditingController(text: p['no_wa_admin'] ?? '6281234567899');
    _bannerCtrl = TextEditingController(
      text: p['banner_pengumuman'] ??
          'CampusTrade: Bursa inventaris kos mahasiswa terverifikasi di area Kampus UPI YPTK Padang.',
    );
  }

  @override
  void dispose() {
    _feeStandarCtrl.dispose();
    _feeKecilCtrl.dispose();
    _feeBesarCtrl.dispose();
    _ongkirDasarCtrl.dispose();
    _ongkirKmCtrl.dispose();
    _handlingBeratCtrl.dispose();
    _namaBankCtrl.dispose();
    _nomorRekCtrl.dispose();
    _atasNamaRekCtrl.dispose();
    _noWaCtrl.dispose();
    _bannerCtrl.dispose();
    super.dispose();
  }

  void _saveSettings() {
    widget.appState.updatePlatformSettings({
      'fee_verifikasi_standar': _feeStandarCtrl.text.trim(),
      'fee_verifikasi_kecil': _feeKecilCtrl.text.trim(),
      'fee_verifikasi_besar': _feeBesarCtrl.text.trim(),
      'ongkir_dasar': _ongkirDasarCtrl.text.trim(),
      'ongkir_per_km': _ongkirKmCtrl.text.trim(),
      'biaya_handling_berat': _handlingBeratCtrl.text.trim(),
      'nama_bank': _namaBankCtrl.text.trim(),
      'nomor_rekening': _nomorRekCtrl.text.trim(),
      'atas_nama_rekening': _atasNamaRekCtrl.text.trim(),
      'no_wa_admin': _noWaCtrl.text.trim(),
      'banner_pengumuman': _bannerCtrl.text.trim(),
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Parameter tarif, ongkir, dan rekening Rekber berhasil diperbarui untuk seluruh Checkout.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final bool isWide = (widget.width / textScale) >= 760;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _adminModuleHeader(
          eyebrow: 'PARAMETER TRANSAKSI CHECKOUT & REKBER',
          title: 'Tarif Fee Rekber, Kurir Kos & Rekening Bersama',
          subtitle:
              'Perubahan parameter di bawah langsung berlaku pada seluruh simulasi ongkir dan halaman Checkout.',
          trailing: ElevatedButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save_outlined, size: 17),
            label: const Text('Simpan Semua Parameter'),
          ),
        ),
        const SizedBox(height: 16),
        isWide
            ? SwissEqualHeightRow(
                children: [
                  _buildFeeAndCourierCard(stretchFooter: true),
                  _buildRekberBankAndContactCard(stretchFooter: true),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildFeeAndCourierCard(stretchFooter: false),
                  const SizedBox(height: 16),
                  _buildRekberBankAndContactCard(stretchFooter: false),
                ],
              ),
      ],
    );
  }

  Widget _buildFeeAndCourierCard({required bool stretchFooter}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '1. TARIF VERIFIKASI QC & FORMULA KURIR KOS',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.adminTextIndigo,
            ),
          ),
          const SizedBox(height: 14),
          _settingField(
            'Fee Kecil (Buku, Modul, Barang < Rp 50.000) *',
            _feeKecilCtrl,
            isNumber: true,
          ),
          const SizedBox(height: 12),
          _settingField(
            'Fee Standar (Elektronik & Peralatan Kos) *',
            _feeStandarCtrl,
            isNumber: true,
          ),
          const SizedBox(height: 12),
          _settingField(
            'Fee Besar (Perabotan, Gadget, Barang > Rp 250.000) *',
            _feeBesarCtrl,
            isNumber: true,
          ),
          const Divider(height: 24, color: SwissColors.adminHairline),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _settingField(
                  'Ongkir Dasar (Rp) *',
                  _ongkirDasarCtrl,
                  isNumber: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _settingField(
                  'Tarif per KM (Rp) *',
                  _ongkirKmCtrl,
                  isNumber: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _settingField(
            'Tambahan Angkut Perabotan Berat / Kasur (Rp) *',
            _handlingBeratCtrl,
            isNumber: true,
          ),
          if (stretchFooter) const Spacer() else const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Diterapkan otomatis pada kalkulator biaya layanan penjual dan simulasi ongkir kurir di Checkout.',
              style: SwissTheme.sans(
                size: 11,
                color: SwissColors.adminTextLow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRekberBankAndContactCard({required bool stretchFooter}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '2. REKENING PEMBAYARAN REKBER & KONTAK ADMIN',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.adminTextEmerald,
            ),
          ),
          const SizedBox(height: 14),
          _settingField(
              'Nama Bank Rekber (Ditampilkan di Checkout) *', _namaBankCtrl),
          const SizedBox(height: 12),
          _settingField('Nomor Rekening Rekber Resmi *', _nomorRekCtrl),
          const SizedBox(height: 12),
          _settingField(
              'Atas Nama Pemilik Rekening Rekber *', _atasNamaRekCtrl),
          const SizedBox(height: 12),
          _settingField(
              'Nomor WhatsApp Admin Rekber (Format 628...) *', _noWaCtrl),
          const SizedBox(height: 12),
          _settingField('Teks Pengumuman Operasional *', _bannerCtrl,
              maxLines: 2),
          if (stretchFooter) const Spacer() else const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Ditampilkan langsung pada kartu metode pembayaran Checkout dan instruksi transfer invoice pembeli.',
              style: SwissTheme.sans(
                size: 11,
                color: SwissColors.adminTextLow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingField(
    String label,
    TextEditingController ctrl, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SwissTheme.sans(
            size: 12,
            weight: FontWeight.w600,
            color: SwissColors.adminTextHigh,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextHigh),
        ),
      ],
    );
  }
}

/// ============================================================================
/// SHARED DARK CONSOLE CONTROLS, EMPTY STATES, & CHART PAINTERS
/// ============================================================================

/// Header seragam untuk seluruh modul Admin CMS agar posisi judul dan tombol
/// aksi utama selaras di semua tab.
Widget _adminModuleHeader({
  required String eyebrow,
  required String title,
  required String subtitle,
  Widget? trailing,
}) {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: SwissColors.adminPanel,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: SwissColors.adminHairline),
    ),
    child: SwissSplitHeader(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.adminTextIndigo,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: SwissTheme.display(
              size: 18,
              color: SwissColors.adminTextHigh,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: SwissTheme.sans(
              size: 12,
              color: SwissColors.adminTextLow,
            ),
          ),
        ],
      ),
      trailing: trailing,
    ),
  );
}

Widget _filterTabButton({
  required String label,
  required bool active,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? SwissColors.adminPrimaryBtn : SwissColors.adminElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active
              ? SwissColors.adminTextIndigo
              : SwissColors.adminControlBorder,
        ),
      ),
      child: Text(
        label,
        style: SwissTheme.sans(
          size: 11.5,
          weight: FontWeight.w700,
          color: SwissColors.white,
        ),
      ),
    ),
  );
}

/// Bar filter satu baris yang bisa digeser, agar tombol tidak patah ke baris
/// tidak rata di layar sempit.
class _FilterBar extends StatelessWidget {
  final List<Widget> children;
  const _FilterBar({required this.children});

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = [];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (i < children.length - 1) items.add(const SizedBox(width: 8));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(children: items),
    );
  }
}

/// Grup tombol aksi dengan lebar & tinggi seragam. Di layar sempit tombol
/// ditumpuk penuh lebar agar tetap simetris.
class _SymmetricActions extends StatelessWidget {
  final List<Widget> children;
  const _SymmetricActions({required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    if (children.length == 1) {
      return SizedBox(width: double.infinity, child: children.first);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final bool asRow =
            (constraints.maxWidth / textScale) / children.length >= 190;
        final List<Widget> items = [];
        for (int i = 0; i < children.length; i++) {
          items.add(asRow ? Expanded(child: children[i]) : children[i]);
          if (i < children.length - 1) {
            items.add(asRow
                ? const SizedBox(width: 10)
                : const SizedBox(height: 8));
          }
        }
        if (asRow) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        );
      },
    );
  }
}

Widget _statusBadge(String status) {
  final Color bg = status == 'approved'
      ? const Color(0x1F10B981)
      : status == 'pending'
          ? const Color(0x26D97706)
          : const Color(0x26E11D48);
  final Color fg = status == 'approved'
      ? SwissColors.adminTextEmerald
      : status == 'pending'
          ? SwissColors.adminTextAmber
          : SwissColors.adminTextRose;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: fg.withValues(alpha: 0.4)),
    ),
    child: Text(
      status.toUpperCase(),
      style: SwissTheme.mono(size: 9.5, weight: FontWeight.w700, color: fg),
    ),
  );
}

Widget _orderStatusBadge(OrderModel order) {
  Color bg;
  Color fg;
  switch (order.status) {
    case 'menunggu_pembayaran':
    case 'diajukan':
      bg = const Color(0x26D97706);
      fg = SwissColors.adminTextAmber;
      break;
    case 'verifikasi_admin':
      bg = const Color(0x266366F1);
      fg = SwissColors.adminTextIndigo;
      break;
    case 'dijadwalkan':
    case 'selesai':
      bg = const Color(0x1F10B981);
      fg = SwissColors.adminTextEmerald;
      break;
    case 'dibatalkan':
    default:
      bg = const Color(0x26E11D48);
      fg = SwissColors.adminTextRose;
      break;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: fg.withValues(alpha: 0.4)),
    ),
    child: Text(
      order.statusLabel,
      style: SwissTheme.mono(size: 10, weight: FontWeight.w700, color: fg),
    ),
  );
}

Widget _buildDarkEmptyState({
  required IconData icon,
  required String title,
  required String subtitle,
  VoidCallback? onReset,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: SwissColors.adminPanel,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: SwissColors.adminHairline),
    ),
    child: Column(
      children: [
        Icon(icon, size: 36, color: SwissColors.adminTextLow),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: SwissTheme.sans(size: 12, color: SwissColors.adminTextLow),
        ),
        if (onReset != null) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Reset Filter'),
          ),
        ],
      ],
    ),
  );
}

class _WeeklyLineChartPainter extends CustomPainter {
  final List<MapEntry<String, int>> series;
  _WeeklyLineChartPainter({required this.series});

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;

    const double leftPad = 28;
    const double bottomPad = 24;
    const double topPad = 12;
    const double rightPad = 12;

    final double chartW = size.width - leftPad - rightPad;
    final double chartH = size.height - topPad - bottomPad;
    if (chartW <= 0 || chartH <= 0) return;

    final int maxVal =
        series.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final double safeMax = (maxVal <= 0 ? 5 : maxVal * 1.15).toDouble();

    final Paint gridPaint = Paint()
      ..color = SwissColors.adminHairline
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final double y = topPad + (chartH * (i / 4));
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y),
          gridPaint);

      final int tickVal = ((1 - (i / 4)) * safeMax).round();
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: '$tickVal',
          style: SwissTheme.mono(size: 9, color: SwissColors.adminTextLow),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final List<Offset> pts = [];
    for (int i = 0; i < series.length; i++) {
      final double x = series.length == 1
          ? leftPad + chartW / 2
          : leftPad + (chartW * (i / (series.length - 1)));
      final double normY = (series[i].value / safeMax).clamp(0.0, 1.0);
      final double y = topPad + chartH * (1 - normY);
      pts.add(Offset(x, y));

      final String shortLabel = series[i].key.split(' ').first;
      final TextPainter labelTp = TextPainter(
        text: TextSpan(
          text: shortLabel,
          style: SwissTheme.mono(size: 9, color: SwissColors.adminTextLow),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelTp.paint(
        canvas,
        Offset(x - labelTp.width / 2, size.height - bottomPad + 6),
      );
    }

    final Path linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      linePath.lineTo(pts[i].dx, pts[i].dy);
    }

    final Paint strokePaint = Paint()
      ..color = SwissColors.adminTextIndigo
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(linePath, strokePaint);

    final Paint dotFill = Paint()..color = SwissColors.adminTextIndigo;
    for (final p in pts) {
      canvas.drawCircle(p, 4, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyLineChartPainter oldDelegate) => true;
}

class _CategoryDonutPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  _CategoryDonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final int total = values.fold(0, (a, b) => a + b);
    if (total <= 0) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) * 0.40;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    const double gapAngle = 0.05;

    double startAngle = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final double fullSweep = (values[i] / total) * 2 * math.pi;
      final double sweep =
          values.length > 1 ? math.max(0.02, fullSweep - gapAngle) : fullSweep;
      final Paint segPaint = Paint()
        ..color = colors[i % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22;
      canvas.drawArc(rect, startAngle, sweep, false, segPaint);
      startAngle += fullSweep;
    }

    final Paint innerHole = Paint()..color = SwissColors.adminPanel;
    canvas.drawCircle(center, radius - 12, innerHole);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
