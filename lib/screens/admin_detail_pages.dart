import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/geospatial_map_widget.dart';
import '../widgets/product_image_box.dart';
import 'chat_room_screen.dart';

/// ============================================================================
/// DEDICATED FULL-PAGE ADMIN WORKFLOW SCREENS (ZERO-MODAL CONSOLE ARCHITECTURE)
/// ============================================================================
/// 1. AdminOrderProcessPage   : Audit Pembayaran Rekber, Jadwal COD/Kurir, & Pencairan
/// 2. AdminProductEditorPage  : Inspeksi Fisik QC, Persetujuan/Penolakan, & Edit Unit
/// 3. AdminKtmInspectionPage  : Pemeriksaan Berkas KTM/KRS & Catatan Validasi
/// 4. AdminUserFormPage       : Tambah Akun Baru / Sunting Akun & Reset Sandi
/// 5. AdminCodSpotFormPage    : Tambah / Sunting Titik COD dengan Peta Pinpoint Interaktif

class AdminOrderProcessPage extends StatefulWidget {
  final CampusTradeState appState;
  final int orderId;

  const AdminOrderProcessPage({
    super.key,
    required this.appState,
    required this.orderId,
  });

  @override
  State<AdminOrderProcessPage> createState() => _AdminOrderProcessPageState();
}

class _AdminOrderProcessPageState extends State<AdminOrderProcessPage> {
  final TextEditingController _manualRefCtrl = TextEditingController();
  final TextEditingController _cancelReasonCtrl = TextEditingController();
  late String _selectedCodSpot;
  late String _selectedSchedule;
  bool _showCancelInput = false;

  static const List<String> _schedules = [
    'Pagi Sebelum Kuliah (08.30 - 10.00 WIB)',
    'Istirahat Siang (12.00 - 13.30 WIB)',
    'Sore Selesai Kuliah (16.00 - 17.30 WIB)',
  ];

  @override
  void initState() {
    super.initState();
    final OrderModel? order = widget.appState.findOrderById(widget.orderId);
    final spots = widget.appState.activeCodSpots;
    _selectedCodSpot = order?.titikCod ??
        (spots.isNotEmpty ? spots.first.namaTitik : 'Lobi UPI Convention Center (UCC)');
    if (!spots.any((s) => s.namaTitik == _selectedCodSpot) && spots.isNotEmpty) {
      _selectedCodSpot = spots.first.namaTitik;
    }
    _selectedSchedule = order?.jadwalSerahTerima ?? _schedules.last;
    if (!_schedules.contains(_selectedSchedule)) {
      _selectedSchedule = _schedules.last;
    }
    _manualRefCtrl.text = order?.buktiPembayaranRef ?? '';
    widget.appState.addListener(_onStateChanged);
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChanged);
    _manualRefCtrl.dispose();
    _cancelReasonCtrl.dispose();
    super.dispose();
  }

  void _openBuyerChat(OrderModel order, ProductModel? prod) {
    if (order.buyerId == null) return;
    final String title = prod?.namaBarang ?? 'Barang #${order.productId}';
    final String loc = order.metodePenyerahan == 'antar_admin'
        ? 'Alamat Antar Kos: ${order.alamatAntar ?? '-'}'
        : 'Titik COD Kampus: ${order.titikCod}';
    final String draft = 'Halo ${order.namaPenerima}, '
        'Tim Rekber mengonfirmasi ${order.kodeInvoice} ($title). '
        'Status: ${order.statusLabel}. $loc. Jadwal: ${order.jadwalSerahTerima}.';
    final ChatThreadModel? thread = widget.appState.openOrCreateOrderChat(
      order: order,
      targetUserId: order.buyerId,
    );
    if (thread == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          appState: widget.appState,
          threadId: thread.id,
          isAdminMode: true,
          initialDraft: draft,
        ),
      ),
    );
  }

  void _openSellerChat(OrderModel order, ProductModel? prod) {
    final int? sellerId = order.sellerId ?? prod?.userId;
    if (sellerId == null) return;
    final String sellerName = prod?.namaPenjual ?? 'Penjual';
    final String title = prod?.namaBarang ?? 'Barang #${order.productId}';
    final String draft = 'Halo $sellerName, '
        'barang "$title" telah dipesan melalui Rekber (${order.kodeInvoice}). '
        'Mohon siapkan unit sesuai kondisi QC untuk ${order.titikCod} (${order.jadwalSerahTerima}).';
    final ChatThreadModel? thread = widget.appState.openOrCreateOrderChat(
      order: order,
      targetUserId: sellerId,
    );
    if (thread == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(
          appState: widget.appState,
          threadId: thread.id,
          isAdminMode: true,
          initialDraft: draft,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OrderModel? order = widget.appState.findOrderById(widget.orderId);
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        backgroundColor: SwissColors.adminVoid,
        appBar: AppBar(
          backgroundColor: SwissColors.adminPanel,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: SwissColors.adminTextHigh),
            tooltip: 'Kembali ke Daftar Transaksi',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            order != null
                ? 'Audit & Proses Rekber ${order.kodeInvoice}'
                : 'Audit Pesanan',
            style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
          ),
        ),
        body: order == null
            ? Center(
                child: Text(
                  'Data pesanan tidak ditemukan.',
                  style: SwissTheme.sans(size: 13, color: SwissColors.adminTextLow),
                ),
              )
            : SafeArea(
                top: false,
                child: _adminCenteredScrollBody(
                  isDesktop: isDesktop,
                  maxWidth: 960,
                  child: _buildBody(order, isDesktop),
                ),
              ),
      ),
    );
  }

  Widget _buildBody(OrderModel order, bool isDesktop) {
    final ProductModel? prod = widget.appState.findProductById(order.productId);
    final UserModel? buyer = widget.appState.findUserById(order.buyerId);
    final int sellerNetPayout = order.hargaBarang;
    final int platformRevenue = order.feeAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Status & Stepper Card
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
              SwissSplitHeader(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'STATUS TRANSAKSI REKBER',
                      style: SwissTheme.mono(
                        size: 10,
                        color: SwissColors.adminTextIndigo,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.statusLabel,
                      style: SwissTheme.display(
                        size: 18,
                        color: SwissColors.adminTextHigh,
                      ),
                    ),
                  ],
                ),
                trailing: _buildDarkOrderBadge(order),
              ),
              if (order.status == 'dibatalkan' &&
                  order.alasanBatal != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0x26E11D48),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: SwissColors.adminTextRose),
                  ),
                  child: Text(
                    'Alasan Pembatalan: ${order.alasanBatal}',
                    style: SwissTheme.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: SwissColors.adminTextHigh,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Escrow Accounting & Item Breakdown (Symmetric 50/50 Equal Height)
        isDesktop
            ? SwissEqualHeightRow(
                children: [
                  _buildPartiesAndProductCard(order, prod, buyer),
                  _buildEscrowAccountingCard(
                    order,
                    sellerNetPayout,
                    platformRevenue,
                    stretchBottom: true,
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPartiesAndProductCard(order, prod, buyer),
                  const SizedBox(height: 16),
                  _buildEscrowAccountingCard(
                    order,
                    sellerNetPayout,
                    platformRevenue,
                    stretchBottom: false,
                  ),
                ],
              ),
        const SizedBox(height: 16),

        // 3. Logistics & Admin Operational Decision Panel
        if (order.status != 'selesai' && order.status != 'dibatalkan') ...[
          _buildOperationalActionCard(order),
          const SizedBox(height: 16),
        ],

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
              Text(
                'KOORDINASI CHAT IN-APP PEMBELI & PENJUAL',
                style: SwissTheme.mono(
                  size: 10,
                  color: SwissColors.adminTextLow,
                ),
              ),
              const SizedBox(height: 12),
              SwissSymmetricActions(
                children: [
                  OutlinedButton.icon(
                    onPressed: order.buyerId != null
                        ? () => _openBuyerChat(order, prod)
                        : null,
                    icon: const Icon(Icons.chat_bubble_outline, size: 17),
                    label: const Text('Chat Pembeli In-App'),
                  ),
                  OutlinedButton.icon(
                    onPressed: (order.sellerId ?? prod?.userId) != null
                        ? () => _openSellerChat(order, prod)
                        : null,
                    icon: const Icon(Icons.storefront_outlined, size: 17),
                    label: const Text('Chat Penjual In-App'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPartiesAndProductCard(
    OrderModel order,
    ProductModel? prod,
    UserModel? buyer,
  ) {
    final String prodName = prod?.namaBarang ?? 'Barang #${order.productId}';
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
            'UNIT BARANG & PIHAK TRANSAKSI',
            style: SwissTheme.mono(size: 10, color: SwissColors.adminTextLow),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ProductImageBox(
                imageUrl: prod?.foto ?? '',
                productName: prodName,
                category: prod?.kategori ?? 'Inventaris Kos',
                width: 60,
                height: 60,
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
                      'ID #${order.productId} • ${prod?.kategori ?? '-'}',
                      style: SwissTheme.mono(
                        size: 10.5,
                        color: SwissColors.adminTextLow,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24, color: SwissColors.adminHairline),
          _darkDetailRow(
            'Pembeli / Penerima',
            '${order.namaPenerima} (${order.kontakPenerima})',
          ),
          _darkDetailRow(
            'Status KTM Pembeli',
            buyer != null
                ? '@${buyer.username} (${buyer.statusVerifikasi.toUpperCase()})'
                : 'Terdaftar',
          ),
          _darkDetailRow(
            'Penjual Mahasiswa',
            '${prod?.namaPenjual ?? '-'} (${prod?.waPenjual ?? '-'})',
          ),
          _darkDetailRow('Lokasi Kos Asal', prod?.lokasiKos ?? '-'),
          _darkDetailRow('Metode Serah Terima', order.deliveryMethodLabel),
          _darkDetailRow(
            order.metodePenyerahan == 'antar_admin'
                ? 'Alamat Kos Tujuan'
                : 'Titik COD Kampus',
            order.metodePenyerahan == 'antar_admin'
                ? (order.alamatAntar ?? '-')
                : order.titikCod,
          ),
          _darkDetailRow('Jadwal', order.jadwalSerahTerima),
          if (order.catatanPembeli.isNotEmpty)
            _darkDetailRow('Catatan Pembeli', order.catatanPembeli),
        ],
      ),
    );
  }

  Widget _buildEscrowAccountingCard(
    OrderModel order,
    int sellerNetPayout,
    int platformRevenue, {
    required bool stretchBottom,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PEMBUKUAN DANA REKBER (ESCROW)',
            style: SwissTheme.mono(
              size: 10,
              color: SwissColors.adminTextEmerald,
            ),
          ),
          const SizedBox(height: 12),
          _darkDetailRow('Metode Pembayaran', order.paymentMethodLabel),
          _darkDetailRow(
            'Referensi Pembayaran',
            (order.buktiPembayaranRef?.isNotEmpty ?? false)
                ? order.buktiPembayaranRef!
                : 'Belum diinput pembeli',
          ),
          const Divider(height: 20, color: SwissColors.adminHairline),
          _darkDetailRow(
            '1. Dana Diteruskan ke Penjual',
            SwissTheme.formatRupiah(sellerNetPayout),
          ),
          _darkDetailRow(
            '2. Pendapatan Fee QC & Rekber',
            SwissTheme.formatRupiah(platformRevenue),
          ),
          _darkDetailRow(
            '3. Alokasi Ongkir Kurir Kos',
            SwissTheme.formatRupiah(order.ongkir),
          ),
          if (stretchBottom) const Spacer() else const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SwissColors.adminVoid,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SwissColors.adminHairline),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Total Dana Masuk Rekber',
                  style: SwissTheme.display(
                    size: 13.5,
                    color: SwissColors.adminTextHigh,
                  ),
                ),
                Text(
                  SwissTheme.formatRupiah(order.totalBayar),
                  style: SwissTheme.display(
                    size: 16,
                    weight: FontWeight.w900,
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

  Widget _buildOperationalActionCard(OrderModel order) {
    final spots = widget.appState.activeCodSpots;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.adminPanel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.adminControlBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'KEPUTUSAN OPERASIONAL ADMIN REKBER',
            style: SwissTheme.mono(
              size: 10.5,
              weight: FontWeight.w700,
              color: SwissColors.adminTextIndigo,
            ),
          ),
          const SizedBox(height: 14),
          if (order.status == 'menunggu_pembayaran' ||
              order.status == 'verifikasi_admin' ||
              order.status == 'diajukan') ...[
            _darkFieldLabel('Nomor Referensi Mutasi Bank / QRIS Pembeli'),
            TextField(
              controller: _manualRefCtrl,
              style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextHigh),
              decoration: const InputDecoration(
                hintText: 'Contoh: MUTASI-NAGARI-88210 (terverifikasi)',
              ),
            ),
            const SizedBox(height: 12),
            if (order.metodePenyerahan == 'jemput_admin' && spots.isNotEmpty) ...[
              _darkFieldLabel('Penetapan Titik Temu COD Kampus'),
              DropdownButtonFormField<String>(
                initialValue: _selectedCodSpot,
                dropdownColor: SwissColors.adminPanel,
                isExpanded: true,
                style:
                    SwissTheme.sans(size: 12.5, color: SwissColors.adminTextHigh),
                items: spots
                    .map((s) => DropdownMenuItem(
                          value: s.namaTitik,
                          child: Text(
                            s.namaTitik,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCodSpot = v);
                },
              ),
              const SizedBox(height: 12),
            ],
            _darkFieldLabel('Penetapan Jadwal Serah Terima / Kurir'),
            DropdownButtonFormField<String>(
              initialValue: _selectedSchedule,
              dropdownColor: SwissColors.adminPanel,
              isExpanded: true,
              style:
                  SwissTheme.sans(size: 12.5, color: SwissColors.adminTextHigh),
              items: _schedules
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedSchedule = v);
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                widget.appState.adminApproveAndScheduleOrder(
                  orderId: order.id,
                  titikCod: order.metodePenyerahan == 'jemput_admin'
                      ? _selectedCodSpot
                      : null,
                  jadwalSerahTerima: _selectedSchedule,
                  manualPaymentRef: _manualRefCtrl.text,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Pesanan ${order.kodeInvoice} diverifikasi & dijadwalkan.'),
                  ),
                );
              },
              icon: const Icon(Icons.event_available, size: 18),
              label: const Text('Setujui Pembayaran & Jadwalkan Serah Terima'),
            ),
            const SizedBox(height: 10),
          ],
          if (order.status == 'dijadwalkan') ...[
            ElevatedButton.icon(
              onPressed: () {
                widget.appState.updateOrderStatus(order.id, 'selesai');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Pesanan ${order.kodeInvoice} selesai. Dana Rekber dicairkan ke penjual.'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.verifiedEmerald,
              ),
              icon: const Icon(Icons.task_alt, size: 18),
              label: const Text(
                  'Konfirmasi Serah Terima Selesai & Cairkan Dana ke Penjual'),
            ),
            const SizedBox(height: 10),
          ],
          if (!_showCancelInput)
            OutlinedButton.icon(
              onPressed: () => setState(() => _showCancelInput = true),
              style: OutlinedButton.styleFrom(
                foregroundColor: SwissColors.adminTextRose,
                side: const BorderSide(color: SwissColors.adminTextRose),
              ),
              icon: const Icon(Icons.cancel_outlined, size: 17),
              label: const Text('Batalkan Pesanan & Kembalikan Stok Barang'),
            )
          else ...[
            const Divider(height: 20, color: SwissColors.adminHairline),
            _darkFieldLabel('Alasan Pembatalan Pesanan *'),
            TextField(
              controller: _cancelReasonCtrl,
              style: SwissTheme.sans(size: 12.5, color: SwissColors.adminTextHigh),
              decoration: const InputDecoration(
                hintText:
                    'Contoh: Bukti transfer tidak valid / barang gagal uji fisik QC',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _showCancelInput = false),
                    child: const Text('Urungkan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final String reason = _cancelReasonCtrl.text.trim().isEmpty
                          ? 'Dibatalkan oleh Tim Verifikator Rekber Admin.'
                          : _cancelReasonCtrl.text.trim();
                      widget.appState.cancelOrder(order.id, reason: reason);
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SwissColors.dangerRose,
                    ),
                    child: const Text('Konfirmasi Batalkan'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// ============================================================================
/// 2. FULL-PAGE PRODUCT QC & LISTING EDITOR
/// ============================================================================
class AdminProductEditorPage extends StatefulWidget {
  final CampusTradeState appState;
  final ProductModel product;

  const AdminProductEditorPage({
    super.key,
    required this.appState,
    required this.product,
  });

  @override
  State<AdminProductEditorPage> createState() => _AdminProductEditorPageState();
}

class _AdminProductEditorPageState extends State<AdminProductEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _origPriceCtrl;
  late final TextEditingController _feeCtrl;
  late final TextEditingController _ongkirCtrl;
  late final TextEditingController _condCtrl;
  late final TextEditingController _locCtrl;
  late final TextEditingController _codCtrl;
  late final TextEditingController _qcCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _rejectReasonCtrl;
  late String _category;
  late String _status;
  bool _showRejectBox = false;

  static const List<String> _categories = [
    'Perabotan Kos',
    'Elektronik Kos',
    'Gadget & Komputer',
    'Buku & Modul Kuliah',
    'Peralatan Masak & Makan',
    'Kendaraan & Aksesoris',
    'Fashion & Seragam Kuliah',
    'Kebutuhan Harian & Hobi',
    'Lain-lain',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _titleCtrl = TextEditingController(text: p.namaBarang);
    _priceCtrl = TextEditingController(text: p.harga.toString());
    _origPriceCtrl = TextEditingController(text: p.hargaAsli.toString());
    _feeCtrl = TextEditingController(text: p.biayaVerifikasi.toString());
    _ongkirCtrl = TextEditingController(text: p.biayaOngkir.toString());
    _condCtrl = TextEditingController(text: p.kondisi);
    _locCtrl = TextEditingController(text: p.lokasiKos);
    _codCtrl = TextEditingController(text: p.titikCod);
    _qcCtrl = TextEditingController(text: p.catatanQcAdmin);
    _descCtrl = TextEditingController(text: p.deskripsi);
    _rejectReasonCtrl = TextEditingController();
    _category = _categories.contains(p.kategori) ? p.kategori : _categories.first;
    _status = p.statusVerifikasi;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    _feeCtrl.dispose();
    _ongkirCtrl.dispose();
    _condCtrl.dispose();
    _locCtrl.dispose();
    _codCtrl.dispose();
    _qcCtrl.dispose();
    _descCtrl.dispose();
    _rejectReasonCtrl.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final p = widget.product;
    widget.appState.adminUpdateProduct(
      id: p.id,
      namaBarang: _titleCtrl.text,
      kategori: _category,
      statusVerifikasi: _status,
      harga: int.tryParse(_priceCtrl.text) ?? p.harga,
      hargaAsli: int.tryParse(_origPriceCtrl.text) ?? p.hargaAsli,
      biayaVerifikasi: int.tryParse(_feeCtrl.text) ?? p.biayaVerifikasi,
      biayaOngkir: int.tryParse(_ongkirCtrl.text) ?? p.biayaOngkir,
      kondisi: _condCtrl.text,
      lokasiKos: _locCtrl.text,
      titikCod: _codCtrl.text,
      catatanQcAdmin: _qcCtrl.text,
      deskripsi: _descCtrl.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final p = widget.product;

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        backgroundColor: SwissColors.adminVoid,
        appBar: AppBar(
          backgroundColor: SwissColors.adminPanel,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: SwissColors.adminTextHigh),
            tooltip: 'Kembali ke Daftar Barang',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Inspeksi QC & Edit Barang #${p.id}',
            style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
          ),
        ),
        body: SafeArea(
          top: false,
          child: _adminCenteredScrollBody(
            isDesktop: isDesktop,
            maxWidth: 880,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Quick QC Decision Card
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
                        Row(
                          children: [
                            ProductImageBox(
                              imageUrl: p.foto,
                              productName: p.namaBarang,
                              category: p.kategori,
                              width: 68,
                              height: 68,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.namaBarang,
                                    style: SwissTheme.display(
                                      size: 15,
                                      color: SwissColors.adminTextHigh,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Penjual: ${p.namaPenjual} (NIM: ${p.nimPenjual})',
                                    style: SwissTheme.sans(
                                      size: 12,
                                      color: SwissColors.adminTextLow,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    p.terjual
                                        ? 'Status Stok: SEDANG DALAM PESANAN / TERJUAL'
                                        : 'Status Stok: 1 UNIT TERSEDIA',
                                    style: SwissTheme.mono(
                                      size: 10,
                                      color: p.terjual
                                          ? SwissColors.adminTextAmber
                                          : SwissColors.adminTextEmerald,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_status != 'approved' ||
                            (!_showRejectBox && _status != 'rejected'))
                          SwissSymmetricActions(
                            children: [
                              if (_status != 'approved')
                                ElevatedButton.icon(
                                  onPressed: () {
                                    widget.appState.approveProduct(p.id);
                                    Navigator.of(context).pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        SwissColors.verifiedEmerald,
                                  ),
                                  icon: const Icon(Icons.check_circle_outline,
                                      size: 17),
                                  label:
                                      const Text('Setujui Tayang di Katalog'),
                                ),
                              if (!_showRejectBox && _status != 'rejected')
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      setState(() => _showRejectBox = true),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: SwissColors.adminTextRose,
                                    side: const BorderSide(
                                        color: SwissColors.adminTextRose),
                                  ),
                                  icon: const Icon(Icons.cancel_outlined,
                                      size: 17),
                                  label: const Text('Tolak Kurasi QC'),
                                ),
                            ],
                          ),
                        if (_showRejectBox) ...[
                          const SizedBox(height: 12),
                          _darkFieldLabel('Catatan Alasan Penolakan QC *'),
                          TextField(
                            controller: _rejectReasonCtrl,
                            style: SwissTheme.sans(
                                size: 12.5, color: SwissColors.adminTextHigh),
                            decoration: const InputDecoration(
                              hintText:
                                  'Contoh: Foto tidak sesuai kondisi fisik atau fungsi rusak',
                            ),
                          ),
                          const SizedBox(height: 10),
                          SwissSymmetricActions(
                            children: [
                              OutlinedButton(
                                onPressed: () =>
                                    setState(() => _showRejectBox = false),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  widget.appState.rejectProduct(
                                    p.id,
                                    _rejectReasonCtrl.text,
                                  );
                                  Navigator.of(context).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: SwissColors.dangerRose,
                                ),
                                child: const Text('Simpan Penolakan QC'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Editable Details Form Card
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
                        Text(
                          'PARAMETER BARANG & LAPORAN INSPEKSI QC',
                          style: SwissTheme.mono(
                            size: 10,
                            color: SwissColors.adminTextIndigo,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _darkFieldLabel('Nama Barang *'),
                        TextFormField(
                          controller: _titleCtrl,
                          style: SwissTheme.sans(
                              size: 12.5, color: SwissColors.adminTextHigh),
                          validator: (v) => (v == null || v.trim().length < 4)
                              ? 'Minimal 4 karakter'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        SwissFormRow(
                          first: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Kategori Barang *'),
                              DropdownButtonFormField<String>(
                                initialValue: _category,
                                dropdownColor: SwissColors.adminPanel,
                                isExpanded: true,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                                items: _categories
                                    .map((c) => DropdownMenuItem(
                                        value: c, child: Text(c)))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) setState(() => _category = v);
                                },
                              ),
                            ],
                          ),
                          second: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Status Verifikasi *'),
                              DropdownButtonFormField<String>(
                                initialValue: _status,
                                dropdownColor: SwissColors.adminPanel,
                                isExpanded: true,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'approved',
                                      child: Text('Disetujui (Tayang)')),
                                  DropdownMenuItem(
                                      value: 'pending',
                                      child: Text('Menunggu QC (Pending)')),
                                  DropdownMenuItem(
                                      value: 'rejected',
                                      child: Text('Ditolak QC (Rejected)')),
                                ],
                                onChanged: (v) {
                                  if (v != null) setState(() => _status = v);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwissFormRow(
                          first: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Harga Jual (Rp) *'),
                              TextFormField(
                                controller: _priceCtrl,
                                keyboardType: TextInputType.number,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                          second: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Harga Beli Baru (Rp)'),
                              TextFormField(
                                controller: _origPriceCtrl,
                                keyboardType: TextInputType.number,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwissFormRow(
                          first: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Biaya Verifikasi Rekber (Rp) *'),
                              TextFormField(
                                controller: _feeCtrl,
                                keyboardType: TextInputType.number,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                          second: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Tarif Ongkir Kurir (Rp) *'),
                              TextFormField(
                                controller: _ongkirCtrl,
                                keyboardType: TextInputType.number,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _darkFieldLabel('Grading Kondisi Fisik *'),
                        TextFormField(
                          controller: _condCtrl,
                          style: SwissTheme.sans(
                              size: 12.5, color: SwissColors.adminTextHigh),
                        ),
                        const SizedBox(height: 12),
                        SwissFormRow(
                          first: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Lokasi Kos Penjual *'),
                              TextFormField(
                                controller: _locCtrl,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                          second: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _darkFieldLabel('Titik Temu COD Utama *'),
                              TextFormField(
                                controller: _codCtrl,
                                style: SwissTheme.sans(
                                    size: 12.5,
                                    color: SwissColors.adminTextHigh),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _darkFieldLabel('Laporan Inspeksi Fisik QC Admin *'),
                        TextFormField(
                          controller: _qcCtrl,
                          maxLines: 2,
                          style: SwissTheme.sans(
                              size: 12.5, color: SwissColors.adminTextHigh),
                        ),
                        const SizedBox(height: 12),
                        _darkFieldLabel('Deskripsi Penjual *'),
                        TextFormField(
                          controller: _descCtrl,
                          maxLines: 3,
                          style: SwissTheme.sans(
                              size: 12.5, color: SwissColors.adminTextHigh),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saveChanges,
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: const Text('Simpan Perubahan Data Barang'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 3. FULL-PAGE STUDENT KTM VERIFICATION PAGE
/// ============================================================================
class AdminKtmInspectionPage extends StatefulWidget {
  final CampusTradeState appState;
  final UserModel user;

  const AdminKtmInspectionPage({
    super.key,
    required this.appState,
    required this.user,
  });

  @override
  State<AdminKtmInspectionPage> createState() => _AdminKtmInspectionPageState();
}

class _AdminKtmInspectionPageState extends State<AdminKtmInspectionPage> {
  final TextEditingController _rejectReasonCtrl = TextEditingController();
  bool _showRejectInput = false;

  @override
  void initState() {
    super.initState();
    _rejectReasonCtrl.text = widget.user.catatanPenolakan ?? '';
  }

  @override
  void dispose() {
    _rejectReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final u = widget.user;

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        backgroundColor: SwissColors.adminVoid,
        appBar: AppBar(
          backgroundColor: SwissColors.adminPanel,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: SwissColors.adminTextHigh),
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Validasi Berkas KTM @${u.username}',
            style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
          ),
        ),
        body: SafeArea(
          top: false,
          child: _adminCenteredScrollBody(
            isDesktop: isDesktop,
            maxWidth: 760,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: SwissColors.adminPanel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SwissColors.adminHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'PRATINJAU KARTU IDENTITAS MAHASISWA (KTM / KRS)',
                    style: SwissTheme.mono(
                      size: 10,
                      color: SwissColors.adminTextIndigo,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: SwissColors.adminVoid,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SwissColors.adminControlBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwissSplitHeader(
                          title: Text(
                            'UNIVERSITAS PUTRA INDONESIA YPTK PADANG',
                            style: SwissTheme.mono(
                              size: 10,
                              weight: FontWeight.w700,
                              color: SwissColors.adminTextIndigo,
                            ),
                          ),
                          trailing: Text(
                            'BERKAS: ${u.fotoKtm ?? 'tidak_ada_berkas'}',
                            style: SwissTheme.mono(
                              size: 9.5,
                              color: SwissColors.adminTextLow,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 70,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: SwissColors.adminElevated,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: SwissColors.adminHairline),
                              ),
                              child: Text(
                                u.initials,
                                style: SwissTheme.display(
                                  size: 20,
                                  color: SwissColors.adminTextHigh,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    u.nama,
                                    style: SwissTheme.display(
                                      size: 16,
                                      color: SwissColors.adminTextHigh,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'NIM: ${u.nim}',
                                    style: SwissTheme.mono(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: SwissColors.adminTextEmerald,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    u.jurusan,
                                    style: SwissTheme.sans(
                                      size: 12,
                                      color: SwissColors.adminTextLow,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'WhatsApp: ${u.whatsapp}',
                                    style: SwissTheme.mono(
                                      size: 11,
                                      color: SwissColors.adminTextLow,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _darkDetailRow(
                      'Status Verifikasi Saat Ini', u.statusVerifikasi.toUpperCase()),
                  if (u.catatanPenolakan != null &&
                      u.catatanPenolakan!.isNotEmpty)
                    _darkDetailRow('Catatan Penolakan Sebelumnya', u.catatanPenolakan!),
                  const SizedBox(height: 18),
                  if (u.statusVerifikasi != 'approved') ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        widget.appState.approveUserKtm(u.id);
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SwissColors.verifiedEmerald,
                      ),
                      icon: const Icon(Icons.verified_user_outlined, size: 18),
                      label: const Text('Validasi & Setujui KTM Mahasiswa'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (!_showRejectInput && u.statusVerifikasi != 'rejected')
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _showRejectInput = true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SwissColors.adminTextRose,
                        side: const BorderSide(color: SwissColors.adminTextRose),
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Tolak Berkas KTM dengan Alasan'),
                    ),
                  if (_showRejectInput) ...[
                    const Divider(height: 24, color: SwissColors.adminHairline),
                    _darkFieldLabel('Alasan Penolakan KTM (Ditampilkan ke Mahasiswa) *'),
                    TextField(
                      controller: _rejectReasonCtrl,
                      maxLines: 2,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: const InputDecoration(
                        hintText:
                            'Contoh: Foto KTM terpotong atau NIM tidak sesuai nama',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                setState(() => _showRejectInput = false),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final String reason =
                                  _rejectReasonCtrl.text.trim().isEmpty
                                      ? 'Foto KTM kurang jelas atau data NIM tidak sesuai.'
                                      : _rejectReasonCtrl.text.trim();
                              widget.appState.rejectUserKtm(u.id, reason);
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SwissColors.dangerRose,
                            ),
                            child: const Text('Simpan Penolakan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================================================================
/// 4. FULL-PAGE USER CREATE / EDIT & PASSWORD RESET PAGE
/// ============================================================================
class AdminUserFormPage extends StatefulWidget {
  final CampusTradeState appState;
  final UserModel? existingUser;

  const AdminUserFormPage({
    super.key,
    required this.appState,
    this.existingUser,
  });

  @override
  State<AdminUserFormPage> createState() => _AdminUserFormPageState();
}

class _AdminUserFormPageState extends State<AdminUserFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _nimCtrl;
  late final TextEditingController _namaCtrl;
  late final TextEditingController _jurusanCtrl;
  late final TextEditingController _waCtrl;
  final TextEditingController _passCtrl = TextEditingController();
  late String _status;
  late String _role;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    final u = widget.existingUser;
    _usernameCtrl = TextEditingController(text: u?.username ?? '');
    _nimCtrl = TextEditingController(text: u?.nim ?? '');
    _namaCtrl = TextEditingController(text: u?.nama ?? '');
    _jurusanCtrl = TextEditingController(
        text: u?.jurusan ?? 'Teknik Informatika (Fasilkom)');
    _waCtrl = TextEditingController(text: u?.whatsapp ?? '');
    _status = u?.statusVerifikasi ?? 'approved';
    _role = u?.role ?? 'mahasiswa';
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _nimCtrl.dispose();
    _namaCtrl.dispose();
    _jurusanCtrl.dispose();
    _waCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _errorMsg = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (widget.existingUser == null) {
      final err = widget.appState.adminCreateUser(
        username: _usernameCtrl.text,
        nim: _nimCtrl.text,
        nama: _namaCtrl.text,
        jurusan: _jurusanCtrl.text,
        whatsapp: _waCtrl.text,
        role: _role,
        statusVerifikasi: _status,
        password: _passCtrl.text.trim(),
      );
      if (err != null) {
        setState(() => _errorMsg = err);
        return;
      }
    } else {
      widget.appState.adminUpdateUser(
        id: widget.existingUser!.id,
        nama: _namaCtrl.text,
        jurusan: _jurusanCtrl.text,
        whatsapp: _waCtrl.text,
        statusVerifikasi: _status,
        role: _role,
        newPassword: _passCtrl.text.trim().isEmpty ? null : _passCtrl.text.trim(),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.existingUser != null;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        backgroundColor: SwissColors.adminVoid,
        appBar: AppBar(
          backgroundColor: SwissColors.adminPanel,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: SwissColors.adminTextHigh),
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isEdit
                ? 'Edit Akun @${widget.existingUser!.username}'
                : 'Tambah Akun Pengguna Baru',
            style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
          ),
        ),
        body: SafeArea(
          top: false,
          child: _adminCenteredScrollBody(
            isDesktop: isDesktop,
            maxWidth: 760,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: SwissColors.adminPanel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SwissColors.adminHairline),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_errorMsg != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0x26E11D48),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: SwissColors.adminTextRose),
                        ),
                        child: Text(
                          _errorMsg!,
                          style: SwissTheme.sans(
                            size: 12,
                            weight: FontWeight.w600,
                            color: SwissColors.adminTextHigh,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (!isEdit) ...[
                      SwissFormRow(
                        first: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _darkFieldLabel('Username Unik *'),
                            TextFormField(
                              controller: _usernameCtrl,
                              style: SwissTheme.sans(
                                  size: 12.5,
                                  color: SwissColors.adminTextHigh),
                              decoration: const InputDecoration(
                                hintText: 'Contoh: dimas_if',
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().length < 3)
                                      ? 'Minimal 3 karakter'
                                      : null,
                            ),
                          ],
                        ),
                        second: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _darkFieldLabel('NIM / Identifikasi *'),
                            TextFormField(
                              controller: _nimCtrl,
                              style: SwissTheme.sans(
                                  size: 12.5,
                                  color: SwissColors.adminTextHigh),
                              decoration: const InputDecoration(
                                hintText: 'Contoh: 24101152610301',
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().length < 4)
                                      ? 'NIM wajib diisi'
                                      : null,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      _darkDetailRow(
                          'Identitas Akun Tetap',
                          '@${widget.existingUser!.username} • NIM: ${widget.existingUser!.nim}'),
                      const SizedBox(height: 8),
                    ],
                    _darkFieldLabel('Nama Lengkap *'),
                    TextFormField(
                      controller: _namaCtrl,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: const InputDecoration(
                        hintText: 'Masukkan nama lengkap',
                      ),
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    _darkFieldLabel('Program Studi / Unit *'),
                    TextFormField(
                      controller: _jurusanCtrl,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                    ),
                    const SizedBox(height: 12),
                    _darkFieldLabel('Nomor WhatsApp Aktif *'),
                    TextFormField(
                      controller: _waCtrl,
                      keyboardType: TextInputType.phone,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 081234567890',
                      ),
                      validator: (v) => (v == null || v.trim().length < 9)
                          ? 'Nomor WhatsApp wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    SwissFormRow(
                      first: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Status Verifikasi KTM *'),
                          DropdownButtonFormField<String>(
                            initialValue: _status,
                            dropdownColor: SwissColors.adminPanel,
                            isExpanded: true,
                            style: SwissTheme.sans(
                                size: 12.5, color: SwissColors.adminTextHigh),
                            items: const [
                              DropdownMenuItem(
                                  value: 'approved',
                                  child: Text('Disetujui (Approved)')),
                              DropdownMenuItem(
                                  value: 'pending',
                                  child: Text('Menunggu (Pending)')),
                              DropdownMenuItem(
                                  value: 'rejected',
                                  child: Text('Ditolak (Rejected)')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _status = v);
                            },
                          ),
                        ],
                      ),
                      second: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Peran Otoritas *'),
                          DropdownButtonFormField<String>(
                            initialValue: _role,
                            dropdownColor: SwissColors.adminPanel,
                            isExpanded: true,
                            style: SwissTheme.sans(
                                size: 12.5, color: SwissColors.adminTextHigh),
                            items: const [
                              DropdownMenuItem(
                                  value: 'mahasiswa',
                                  child: Text('Mahasiswa')),
                              DropdownMenuItem(
                                  value: 'admin',
                                  child: Text('Administrator')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _role = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _darkFieldLabel(
                      isEdit
                          ? 'Reset Kata Sandi Baru (Kosongkan jika tidak diubah)'
                          : 'Kata Sandi Awal Akun *',
                    ),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: true,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: InputDecoration(
                        hintText: isEdit
                            ? 'Isi minimal 6 karakter untuk mengganti sandi'
                            : 'Minimal 6 karakter',
                      ),
                      validator: (v) {
                        if (!isEdit && (v == null || v.trim().length < 6)) {
                          return 'Kata sandi awal minimal 6 karakter';
                        }
                        if (isEdit &&
                            v != null &&
                            v.trim().isNotEmpty &&
                            v.trim().length < 6) {
                          return 'Kata sandi baru minimal 6 karakter';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: Text(
                          isEdit ? 'Simpan Perubahan Akun' : 'Buat Akun Baru'),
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
}

/// ============================================================================
/// 5. FULL-PAGE COD SPOT EDITOR WITH INTERACTIVE PINPOINT MAP
/// ============================================================================
class AdminCodSpotFormPage extends StatefulWidget {
  final CampusTradeState appState;
  final CodSpotModel? existingSpot;

  const AdminCodSpotFormPage({
    super.key,
    required this.appState,
    this.existingSpot,
  });

  @override
  State<AdminCodSpotFormPage> createState() => _AdminCodSpotFormPageState();
}

class _AdminCodSpotFormPageState extends State<AdminCodSpotFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _latCtrl;
  late final TextEditingController _lngCtrl;
  late final TextEditingController _descCtrl;
  late String _kategori;
  late String _status;
  late double _lat;
  late double _lng;

  @override
  void initState() {
    super.initState();
    final s = widget.existingSpot;
    _lat = s?.latitude ?? -0.9575;
    _lng = s?.longitude ?? 100.3972;
    _nameCtrl = TextEditingController(text: s?.namaTitik ?? '');
    _latCtrl = TextEditingController(text: _lat.toStringAsFixed(4));
    _lngCtrl = TextEditingController(text: _lng.toStringAsFixed(4));
    _descCtrl = TextEditingController(text: s?.deskripsi ?? '');
    _kategori = s?.kategori ?? 'dalam_kampus';
    _status = s?.status ?? 'aktif';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final double lat = double.tryParse(_latCtrl.text) ?? _lat;
    final double lng = double.tryParse(_lngCtrl.text) ?? _lng;

    if (widget.existingSpot == null) {
      widget.appState.createCodSpot(
        namaTitik: _nameCtrl.text,
        kategori: _kategori,
        status: _status,
        latitude: lat,
        longitude: lng,
        deskripsi: _descCtrl.text,
      );
    } else {
      widget.appState.updateCodSpot(
        id: widget.existingSpot!.id,
        namaTitik: _nameCtrl.text,
        kategori: _kategori,
        status: _status,
        latitude: lat,
        longitude: lng,
        deskripsi: _descCtrl.text,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.existingSpot != null;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final double distKm = ProductModel.calculateDistance(
      ProductModel.campusLat,
      ProductModel.campusLng,
      _lat,
      _lng,
    );

    return Theme(
      data: SwissTheme.darkAdminTheme,
      child: Scaffold(
        backgroundColor: SwissColors.adminVoid,
        appBar: AppBar(
          backgroundColor: SwissColors.adminPanel,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: SwissColors.adminTextHigh),
            tooltip: 'Kembali',
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isEdit ? 'Edit Titik Temu COD' : 'Tambah Titik COD Resmi Baru',
            style: SwissTheme.display(size: 15, color: SwissColors.adminTextHigh),
          ),
        ),
        body: SafeArea(
          top: false,
          child: _adminCenteredScrollBody(
            isDesktop: isDesktop,
            maxWidth: 760,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: SwissColors.adminPanel,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SwissColors.adminHairline),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _darkFieldLabel('Nama Titik Temu COD *'),
                    TextFormField(
                      controller: _nameCtrl,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Halte Utama Kampus UPI YPTK',
                      ),
                      validator: (v) => (v == null || v.trim().length < 4)
                          ? 'Nama titik minimal 4 karakter'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    SwissFormRow(
                      first: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Kategori Zona *'),
                          DropdownButtonFormField<String>(
                            initialValue: _kategori,
                            dropdownColor: SwissColors.adminPanel,
                            isExpanded: true,
                            style: SwissTheme.sans(
                                size: 12.5, color: SwissColors.adminTextHigh),
                            items: const [
                              DropdownMenuItem(
                                  value: 'dalam_kampus',
                                  child: Text('Zona Dalam Kampus')),
                              DropdownMenuItem(
                                  value: 'luar_kampus',
                                  child: Text('Perimeter Gerbang Luar')),
                              DropdownMenuItem(
                                  value: 'publik_terpantau',
                                  child: Text('Area Publik Terpantau 24 Jam')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _kategori = v);
                            },
                          ),
                        ],
                      ),
                      second: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Status Operasional *'),
                          DropdownButtonFormField<String>(
                            initialValue: _status,
                            dropdownColor: SwissColors.adminPanel,
                            isExpanded: true,
                            style: SwissTheme.sans(
                                size: 12.5, color: SwissColors.adminTextHigh),
                            items: const [
                              DropdownMenuItem(
                                  value: 'aktif',
                                  child: Text('Aktif (Muncul di Checkout)')),
                              DropdownMenuItem(
                                  value: 'nonaktif',
                                  child: Text('Nonaktif Sementara')),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _status = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _darkFieldLabel(
                        'Peta Pinpoint Lokasi COD ($distKm km dari Pusat Kampus)'),
                    PinpointPickerMap(
                      latitude: _lat,
                      longitude: _lng,
                      onLocationChanged: (lat, lng) {
                        setState(() {
                          _lat = lat;
                          _lng = lng;
                          _latCtrl.text = lat.toStringAsFixed(4);
                          _lngCtrl.text = lng.toStringAsFixed(4);
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    SwissFormRow(
                      first: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Latitude *'),
                          TextFormField(
                            controller: _latCtrl,
                            style: SwissTheme.mono(
                                size: 12, color: SwissColors.adminTextHigh),
                            onChanged: (v) {
                              final parsed = double.tryParse(v);
                              if (parsed != null) setState(() => _lat = parsed);
                            },
                          ),
                        ],
                      ),
                      second: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _darkFieldLabel('Longitude *'),
                          TextFormField(
                            controller: _lngCtrl,
                            style: SwissTheme.mono(
                                size: 12, color: SwissColors.adminTextHigh),
                            onChanged: (v) {
                              final parsed = double.tryParse(v);
                              if (parsed != null) setState(() => _lng = parsed);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _darkFieldLabel('Deskripsi Keamanan & Patokan Titik Temu *'),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 2,
                      style: SwissTheme.sans(
                          size: 12.5, color: SwissColors.adminTextHigh),
                      decoration: const InputDecoration(
                        hintText:
                            'Contoh: Terpantau pos keamanan gerbang & tersedia stopkontak uji elektronik',
                      ),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Deskripsi minimal 8 karakter'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: Text(
                          isEdit ? 'Perbarui Titik COD' : 'Simpan Titik COD Baru'),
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
}

Widget _adminCenteredScrollBody({
  required bool isDesktop,
  required double maxWidth,
  required Widget child,
}) {
  return SingleChildScrollView(
    padding: EdgeInsets.symmetric(
      horizontal: isDesktop ? 24 : 16,
      vertical: 20,
    ),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}

Widget _darkFieldLabel(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: SwissTheme.sans(
        size: 12,
        weight: FontWeight.w600,
        color: SwissColors.adminTextHigh,
      ),
    ),
  );
}

Widget _darkDetailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(
            label,
            style: SwissTheme.sans(size: 11.5, color: SwissColors.adminTextLow),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: SwissTheme.sans(
              size: 11.5,
              weight: FontWeight.w700,
              color: SwissColors.adminTextHigh,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _buildDarkOrderBadge(OrderModel order) {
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
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
