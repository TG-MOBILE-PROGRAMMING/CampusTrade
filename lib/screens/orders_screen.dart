import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'order_detail_screen.dart';

/// ============================================================================
/// ORDERS SCREEN (DAFTAR PESANAN BELANJA & PENJUALAN MASUK)
/// ============================================================================
/// Pengunjung yang belum login tidak dapat melihat pesanan apa pun.
/// Pengguna yang login hanya melihat pesanan miliknya sendiri (Pembelian Saya
/// dan Penjualan Masuk).
class OrdersScreen extends StatefulWidget {
  final CampusTradeState appState;
  final VoidCallback? onBackToCatalog;

  const OrdersScreen({
    super.key,
    required this.appState,
    this.onBackToCatalog,
  });

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _roleTab = 'buyer'; // 'buyer' or 'seller'
  String _selectedStatusFilter = 'all';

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
    final bool isLoggedIn = widget.appState.isLoggedIn;

    final List<OrderModel> baseOrders = _roleTab == 'buyer'
        ? widget.appState.myBuyerOrders
        : widget.appState.mySellerOrders;

    final List<OrderModel> filteredOrders = baseOrders.where((o) {
      if (_selectedStatusFilter == 'all') return true;
      if (_selectedStatusFilter == 'diproses') {
        return o.status == 'diajukan' || o.status == 'verifikasi_admin';
      }
      return o.status == _selectedStatusFilter;
    }).toList();

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          'Pesanan & Transaksi Saya',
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
        child: !isLoggedIn
            ? _buildGuestLockedState()
            : Column(
                children: [
                  _buildRoleAndStatusHeader(),
                  const Divider(height: 1, color: SwissColors.borderHairline),
                  Expanded(
                    child: filteredOrders.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 24 : 16,
                              vertical: 18,
                            ),
                            itemCount: filteredOrders.length,
                            itemBuilder: (context, index) {
                              return Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 840),
                                  child: _buildOrderCard(filteredOrders[index]),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildGuestLockedState() {
    return Center(
      child: Padding(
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
                  'Masuk Akun untuk Melihat Pesanan',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 17, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Halaman pesanan dan pelacakan Rekber hanya tersedia bagi pengguna yang sudah masuk ke akun CampusTrade.',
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
                          builder: (_) => AuthScreen(
                            appState: widget.appState,
                            redirectReason:
                                'Masuk akun untuk memantau pesanan belanja dan penjualan Anda.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Masuk atau Daftar Akun'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleAndStatusHeader() {
    final int buyCount = widget.appState.myBuyerOrders.length;
    final int sellCount = widget.appState.mySellerOrders.length;

    return Container(
      color: SwissColors.canvasPure,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildRoleSegment(
                        'buyer',
                        'Pembelian Saya ($buyCount)',
                      ),
                    ),
                    Expanded(
                      child: _buildRoleSegment(
                        'seller',
                        'Penjualan Masuk ($sellCount)',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('Semua', 'all'),
                    _buildFilterChip('Menunggu Bayar', 'menunggu_pembayaran'),
                    _buildFilterChip('Verifikasi Admin', 'diproses'),
                    _buildFilterChip('Dijadwalkan', 'dijadwalkan'),
                    _buildFilterChip('Selesai', 'selesai'),
                    _buildFilterChip('Dibatalkan', 'dibatalkan'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSegment(String key, String label) {
    final bool active = _roleTab == key;
    return InkWell(
      onTap: () => setState(() => _roleTab = key),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? SwissColors.canvasPure : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: SwissTheme.display(
            size: 12,
            weight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? SwissColors.inkPrimary : SwissColors.inkSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final bool isSelected = _selectedStatusFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: SwissTheme.sans(
          size: 11,
          weight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: isSelected ? Colors.white : SwissColors.inkPrimary,
        ),
        backgroundColor: SwissColors.canvasPure,
        selectedColor: SwissColors.rauschCoral,
        side: BorderSide(
          color:
              isSelected ? SwissColors.rauschCoral : SwissColors.controlBorder,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        onSelected: (_) => setState(() => _selectedStatusFilter = value),
      ),
    );
  }

  Widget _buildEmptyState() {
    final bool isBuyerTab = _roleTab == 'buyer';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 32,
                color: SwissColors.inkMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isBuyerTab
                  ? 'Belum Ada Pesanan Pembelian'
                  : 'Belum Ada Pesanan Masuk pada Iklan Anda',
              textAlign: TextAlign.center,
              style: SwissTheme.display(size: 16, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              isBuyerTab
                  ? 'Pilih barang kos dari katalog, lanjutkan ke halaman Checkout, dan pantau status Rekber Anda di sini.'
                  : 'Saat mahasiswa lain membeli barang yang Anda pasang di katalog, rincian pesanannya akan tampil di sini.',
              textAlign: TextAlign.center,
              style: SwissTheme.sans(size: 12, color: SwissColors.inkSecondary),
            ),
            if (isBuyerTab && widget.onBackToCatalog != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: widget.onBackToCatalog,
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: const Text('Belanja di Katalog'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final ProductModel? product =
        widget.appState.findProductById(order.productId);
    final String title =
        product?.namaBarang ?? 'Barang Inventaris #${order.productId}';
    final String seller =
        product?.namaPenjual ?? 'Penjual Mahasiswa Terverifikasi';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(
                appState: widget.appState,
                orderId: order.id,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwissSplitHeader(
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        order.kodeInvoice,
                        style: SwissTheme.mono(
                          size: 10.5,
                          weight: FontWeight.w700,
                          color: SwissColors.inkPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                      style: SwissTheme.sans(
                          size: 11, color: SwissColors.inkSecondary),
                    ),
                  ],
                ),
                trailing: _buildStatusBadge(order),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: SwissColors.borderHairline),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProductImageBox(
                    imageUrl: product?.foto ?? '',
                    productName: title,
                    category: product?.kategori ?? 'Inventaris Kos',
                    width: 56,
                    height: 56,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: SwissTheme.display(
                            size: 13.5,
                            weight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _roleTab == 'buyer'
                              ? 'Penjual: $seller'
                              : 'Pembeli: ${order.namaPenerima}',
                          style: SwissTheme.sans(
                            size: 11.5,
                            color: SwissColors.inkSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              order.metodePenyerahan == 'antar_admin'
                                  ? Icons.local_shipping_outlined
                                  : Icons.place_outlined,
                              size: 14,
                              color: SwissColors.escrowIndigo,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                order.metodePenyerahan == 'antar_admin'
                                    ? 'Antar Kurir ke Kos (${order.alamatAntar ?? 'Alamat Kos'})'
                                    : 'COD Kampus: ${order.titikCod}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SwissTheme.sans(
                                  size: 11,
                                  weight: FontWeight.w700,
                                  color: SwissColors.escrowIndigo,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: SwissColors.escrowBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.paymentMethodLabel,
                      style: SwissTheme.sans(
                        size: 11,
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                    Text(
                      SwissTheme.formatRupiah(order.totalBayar),
                      style: SwissTheme.display(
                        size: 14,
                        weight: FontWeight.w900,
                        color: SwissColors.rauschCoral,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_roleTab == 'buyer' &&
                      order.status == 'menunggu_pembayaran')
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(
                              appState: widget.appState,
                              orderId: order.id,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.payments_outlined, size: 16),
                      label: const Text('Bayar & Konfirmasi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SwissColors.escrowIndigo,
                      ),
                    )
                  else if (_roleTab == 'buyer' &&
                      order.status == 'dijadwalkan')
                    ElevatedButton.icon(
                      onPressed: () {
                        widget.appState.confirmOrderReceived(order.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: SwissColors.verifiedEmerald,
                            content: Text(
                              'Pesanan selesai. Dana Rekber diteruskan ke penjual.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.task_alt, size: 16),
                      label: const Text('Pesanan Diterima'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SwissColors.verifiedEmerald,
                      ),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(
                              appState: widget.appState,
                              orderId: order.id,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.receipt_outlined, size: 16),
                      label: const Text('Rincian & Lacak'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(OrderModel order) {
    Color bg;
    Color fg;

    switch (order.status) {
      case 'menunggu_pembayaran':
      case 'diajukan':
        bg = SwissColors.amber100;
        fg = SwissColors.amber800;
        break;
      case 'verifikasi_admin':
        bg = SwissColors.indigo100;
        fg = SwissColors.indigo800;
        break;
      case 'dijadwalkan':
      case 'selesai':
        bg = SwissColors.emerald100;
        fg = SwissColors.emerald800;
        break;
      case 'dibatalkan':
      default:
        bg = SwissColors.rose100;
        fg = SwissColors.rose700;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        order.statusLabel,
        style: SwissTheme.mono(
          size: 10,
          weight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
