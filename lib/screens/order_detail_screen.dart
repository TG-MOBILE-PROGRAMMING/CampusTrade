import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'chat_room_screen.dart';
import 'orders_screen.dart';
import 'product_detail_screen.dart';

/// ============================================================================
/// ORDER DETAIL & PAYMENT CONFIRMATION SCREEN (INVOICE & PELACAKAN REKBER)
/// ============================================================================
class OrderDetailScreen extends StatefulWidget {
  final CampusTradeState appState;
  final int orderId;
  final List<int> additionalOrderIds;
  final bool fromCheckout;

  const OrderDetailScreen({
    super.key,
    required this.appState,
    required this.orderId,
    this.additionalOrderIds = const [],
    this.fromCheckout = false,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final TextEditingController _paymentRefCtrl = TextEditingController();
  String? _paymentError;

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
    _paymentRefCtrl.dispose();
    super.dispose();
  }

  void _submitPaymentConfirmation(OrderModel order) {
    setState(() => _paymentError = null);
    final String? err = widget.appState.confirmOrderPayment(
      order.id,
      _paymentRefCtrl.text,
    );
    if (err != null) {
      setState(() => _paymentError = err);
      return;
    }

    // Jika checkout multi-pesanan, konfirmasi sekaligus pesanan gabungannya
    for (final extraId in widget.additionalOrderIds) {
      final extra = widget.appState.findOrderById(extraId);
      if (extra != null && extra.status == 'menunggu_pembayaran') {
        widget.appState.confirmOrderPayment(extraId, _paymentRefCtrl.text);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: SwissColors.verifiedEmerald,
        content: Text(
          'Bukti pembayaran berhasil dikirim. Admin sedang memverifikasi transaksi Anda.',
        ),
      ),
    );
  }

  Future<void> _promptCancelOrder(OrderModel order) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Batalkan Pesanan?',
          style: SwissTheme.display(size: 16, weight: FontWeight.w800),
        ),
        content: Text(
          'Pesanan ${order.kodeInvoice} akan dibatalkan dan barang akan dikembalikan ke katalog aktif.',
          style: SwissTheme.sans(size: 12.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Kembali'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: SwissColors.dangerRose,
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final String? err = widget.appState.cancelOrder(order.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor:
              err == null ? SwissColors.inkPrimary : SwissColors.dangerRose,
          content: Text(
            err ?? 'Pesanan ${order.kodeInvoice} telah dibatalkan.',
          ),
        ),
      );
    }
  }

  void _confirmReceived(OrderModel order) {
    final String? err = widget.appState.confirmOrderReceived(order.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            err == null ? SwissColors.verifiedEmerald : SwissColors.dangerRose,
        content: Text(
          err ??
              'Barang dikonfirmasi diterima. Dana Rekber diteruskan ke penjual.',
        ),
      ),
    );
  }

  void _openAdminOrderChat(OrderModel order) {
    final ChatThreadModel? thread =
        widget.appState.openOrCreateOrderChat(order: order);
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

  void _openCounterpartyOrderChat(OrderModel order) {
    final int? myId = widget.appState.currentUser?.id;
    final int? targetId =
        myId == order.buyerId ? order.sellerId : order.buyerId;
    if (targetId == null) return;
    final ChatThreadModel? thread = widget.appState.openOrCreateOrderChat(
      order: order,
      targetUserId: targetId,
    );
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

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final OrderModel? order = widget.appState.findOrderById(widget.orderId);

    if (order == null) {
      return Scaffold(
        backgroundColor: SwissColors.canvasWarm,
        appBar: AppBar(
          backgroundColor: SwissColors.canvasPure,
          title: Text('Rincian Pesanan', style: SwissTheme.display(size: 16)),
        ),
        body: Center(
          child: Text(
            'Data pesanan tidak ditemukan.',
            style: SwissTheme.sans(size: 13),
          ),
        ),
      );
    }

    final ProductModel? product =
        widget.appState.findProductById(order.productId);
    final UserModel? currentUser = widget.appState.currentUser;
    final bool isBuyer =
        currentUser != null && order.buyerId == currentUser.id;
    final bool canCancel = order.status != 'selesai' &&
        order.status != 'dibatalkan' &&
        (isBuyer || currentUser?.role == 'admin');
    final bool canComplete = isBuyer &&
        (order.status == 'dijadwalkan' ||
            order.status == 'verifikasi_admin' ||
            order.status == 'diajukan');

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Rincian Pesanan',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => OrdersScreen(appState: widget.appState),
                ),
              );
            },
            icon: const Icon(Icons.receipt_long_outlined, size: 17),
            label: const Text('Daftar Pesanan'),
          ),
          const SizedBox(width: 8),
        ],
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
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.fromCheckout) ...[
                    _buildCheckoutSuccessBanner(order),
                    const SizedBox(height: 16),
                  ],
                  _buildStatusProgressCard(order),
                  const SizedBox(height: 16),
                  if (order.status == 'menunggu_pembayaran' && isBuyer) ...[
                    _buildPaymentInstructionCard(order),
                    const SizedBox(height: 16),
                  ],
                  _buildProductAndCostCard(order, product),
                  const SizedBox(height: 16),
                  _buildDeliveryDetailsCard(order),
                  const SizedBox(height: 16),
                  _buildActionButtonsCard(
                    order: order,
                    product: product,
                    canComplete: canComplete,
                    canCancel: canCancel,
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckoutSuccessBanner(OrderModel order) {
    final int totalCreated = 1 + widget.additionalOrderIds.length;
    return SwissSuccessReveal(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SwissColors.emerald50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: SwissColors.verifiedEmerald.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle,
              color: SwissColors.verifiedEmerald,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalCreated > 1
                        ? '$totalCreated Pesanan Berhasil Dibuat dari Checkout'
                        : 'Pesanan ${order.kodeInvoice} Berhasil Dibuat',
                    style: SwissTheme.display(
                      size: 14,
                      weight: FontWeight.w800,
                      color: SwissColors.emerald900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.status == 'menunggu_pembayaran'
                        ? 'Selesaikan pembayaran Rekber sesuai instruksi di bawah agar Admin segera menjadwalkan pemeriksaan fisik barang.'
                        : 'Pesanan tunai Pos Rekber telah tercatat dan menunggu penjadwalan serah terima di kampus.',
                    style: SwissTheme.sans(
                      size: 11.5,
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
    );
  }

  Widget _buildStatusProgressCard(OrderModel order) {
    final int step = order.progressStep;
    final List<String> labels = [
      'Pembayaran',
      'Verifikasi & QC',
      'Jadwal COD/Kurir',
      'Selesai',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwissSplitHeader(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.kodeInvoice,
                  style: SwissTheme.mono(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dibuat pada ${order.createdAt.day.toString().padLeft(2, '0')}/${order.createdAt.month.toString().padLeft(2, '0')}/${order.createdAt.year}',
                  style: SwissTheme.sans(
                    size: 11,
                    color: SwissColors.inkSecondary,
                  ),
                ),
              ],
            ),
            trailing: _buildStatusChip(order),
          ),
          const SizedBox(height: 16),
          if (order.status == 'dibatalkan')
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SwissColors.rose50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SwissColors.rose200),
              ),
              child: Text(
                'Alasan pembatalan: ${order.alasanBatal ?? 'Dibatalkan sebelum transaksi selesai.'}',
                style: SwissTheme.sans(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: SwissColors.dangerRose,
                ),
              ),
            )
          else
            Row(
              children: List.generate(labels.length, (i) {
                final bool active = step >= i;
                final Duration dur =
                    SwissMotion.duration(context, SwissMotion.normal);
                return Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AnimatedContainer(
                              duration: dur,
                              curve: SwissMotion.curveOut,
                              height: 2.5,
                              color: i == 0
                                  ? Colors.transparent
                                  : (step >= i
                                      ? SwissColors.verifiedEmerald
                                      : SwissColors.borderHairline),
                            ),
                          ),
                          AnimatedContainer(
                            duration: dur,
                            curve: SwissMotion.curveOut,
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? SwissColors.verifiedEmerald
                                  : const Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: AnimatedSwitcher(
                              duration: dur,
                              switchInCurve: SwissMotion.curvePop,
                              child: Icon(
                                active ? Icons.check : Icons.circle,
                                key: ValueKey<bool>(active),
                                size: active ? 14 : 7,
                                color: active
                                    ? Colors.white
                                    : SwissColors.inkMuted,
                              ),
                            ),
                          ),
                          Expanded(
                            child: AnimatedContainer(
                              duration: dur,
                              curve: SwissMotion.curveOut,
                              height: 2.5,
                              color: i == labels.length - 1
                                  ? Colors.transparent
                                  : (step > i
                                      ? SwissColors.verifiedEmerald
                                      : SwissColors.borderHairline),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: SwissTheme.sans(
                          size: 10.5,
                          weight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active
                              ? SwissColors.inkPrimary
                              : SwissColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentInstructionCard(OrderModel order) {
    final String bankName =
        widget.appState.platformSettings['nama_bank'] ?? 'Bank Nagari / BSI';
    final String rekNo = widget.appState.platformSettings['nomor_rekening'] ??
        '2100.0210.88888-9';
    final String rekOwner =
        widget.appState.platformSettings['atas_nama_rekening'] ??
            'Rekber CampusTrade UPI YPTK';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.escrowIndigo, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                color: SwissColors.escrowIndigo,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'INSTRUKSI PEMBAYARAN REKBER',
                  style: SwissTheme.mono(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: SwissColors.escrowIndigo,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: SwissColors.escrowBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: SwissColors.escrowBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.paymentMethodLabel,
                  style: SwissTheme.display(size: 13, weight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        order.metodePembayaran == 'rekber_qris'
                            ? 'Merchant QRIS: $rekOwner (ID: CT-QRIS-UPI)'
                            : '$bankName: $rekNo\na.n. $rekOwner',
                        style: SwissTheme.mono(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: SwissColors.inkPrimary,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: rekNo));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content:
                                Text('Nomor rekening Rekber berhasil disalin.'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 14),
                      label: const Text('Salin'),
                    ),
                  ],
                ),
                const Divider(height: 18, color: SwissColors.borderHairline),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Nominal Transfer Tepat:',
                      style: SwissTheme.sans(
                        size: 12,
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                    Text(
                      SwissTheme.formatRupiah(order.totalBayar),
                      style: SwissTheme.display(
                        size: 16,
                        weight: FontWeight.w900,
                        color: SwissColors.rauschCoral,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Nomor Referensi Transfer / Nama Pengirim *',
            style: SwissTheme.sans(
              size: 12,
              weight: FontWeight.w600,
              color: SwissColors.inkPrimary,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _paymentRefCtrl,
            style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
            decoration: InputDecoration(
              hintText: 'Contoh: TRF-NAGARI-99102 a.n. ${order.namaPenerima}',
              errorText: _paymentError,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _submitPaymentConfirmation(order),
              icon: const Icon(Icons.verified_outlined, size: 18),
              label: const Text('Konfirmasi Sudah Bayar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.escrowIndigo,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductAndCostCard(OrderModel order, ProductModel? product) {
    final String title =
        product?.namaBarang ?? 'Barang Inventaris #${order.productId}';
    final String category = product?.kategori ?? 'Inventaris Kos';

    return Container(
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
            'BARANG & RINCIAN BIAYA',
            style: SwissTheme.mono(
              size: 10.5,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: product == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailScreen(
                          appState: widget.appState,
                          product: product,
                        ),
                      ),
                    );
                  },
            borderRadius: BorderRadius.circular(10),
            child: Row(
              children: [
                ProductImageBox(
                  imageUrl: product?.foto ?? '',
                  productName: title,
                  category: category,
                  width: 64,
                  height: 64,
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
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Penjual: ${product?.namaPenjual ?? 'Mahasiswa Terverifikasi'}',
                        style: SwissTheme.sans(
                          size: 11.5,
                          color: SwissColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '1x',
                  style: SwissTheme.mono(
                    size: 12,
                    weight: FontWeight.w700,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: SwissColors.borderHairline),
          ),
          _buildInfoRow('Harga Barang', SwissTheme.formatRupiah(order.hargaBarang)),
          _buildInfoRow(
              'Biaya Verifikasi QC & Rekber', SwissTheme.formatRupiah(order.feeAdmin)),
          _buildInfoRow(
            'Ongkos Kirim Kurir',
            order.ongkir == 0
                ? 'Rp 0 (COD Kampus)'
                : SwissTheme.formatRupiah(order.ongkir),
          ),
          _buildInfoRow('Metode Pembayaran', order.paymentMethodLabel),
          if (order.buktiPembayaranRef != null &&
              order.buktiPembayaranRef!.isNotEmpty)
            _buildInfoRow('Referensi Pembayaran', order.buktiPembayaranRef!),
          const Divider(height: 16, color: SwissColors.borderHairline),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Total Pembayaran',
                style: SwissTheme.display(size: 14, weight: FontWeight.w800),
              ),
              Text(
                SwissTheme.formatRupiah(order.totalBayar),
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
    );
  }

  Widget _buildDeliveryDetailsCard(OrderModel order) {
    return Container(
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
            'INFORMASI PENYERAHAN & PENERIMA',
            style: SwissTheme.mono(
              size: 10.5,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow('Penerima', '${order.namaPenerima} (${order.kontakPenerima})'),
          _buildInfoRow('Metode Penyerahan', order.deliveryMethodLabel),
          if (order.metodePenyerahan == 'antar_admin')
            _buildInfoRow('Alamat Kos Tujuan', order.alamatAntar ?? '-')
          else
            _buildInfoRow('Titik COD Kampus', order.titikCod),
          _buildInfoRow('Jadwal', order.jadwalSerahTerima),
          if (order.catatanPembeli.isNotEmpty)
            _buildInfoRow('Catatan Pembeli', order.catatanPembeli),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 145,
            child: Text(
              label,
              style: SwissTheme.sans(size: 11.5, color: SwissColors.inkSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w700,
                color: SwissColors.inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtonsCard({
    required OrderModel order,
    required ProductModel? product,
    required bool canComplete,
    required bool canCancel,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canComplete) ...[
            ElevatedButton.icon(
              onPressed: () => _confirmReceived(order),
              icon: const Icon(Icons.task_alt, size: 18),
              label: const Text('Konfirmasi Barang Sudah Diterima'),
              style: ElevatedButton.styleFrom(
                backgroundColor: SwissColors.verifiedEmerald,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: () => _openAdminOrderChat(order),
            icon: const Icon(Icons.support_agent_outlined, size: 17),
            label: const Text('Chat Tim Rekber Admin'),
          ),
          if (order.sellerId != null &&
              order.buyerId != null &&
              widget.appState.currentUser != null &&
              widget.appState.currentUser!.role != 'admin') ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _openCounterpartyOrderChat(order),
              icon: const Icon(Icons.chat_bubble_outline, size: 17),
              label: Text(
                widget.appState.currentUser!.id == order.buyerId
                    ? 'Chat Penjual In-App'
                    : 'Chat Pembeli In-App',
              ),
            ),
          ],
          if (canCancel) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: () => _promptCancelOrder(order),
              icon: const Icon(
                Icons.cancel_outlined,
                size: 17,
                color: SwissColors.dangerRose,
              ),
              label: Text(
                'Batalkan Pesanan Ini',
                style: SwissTheme.sans(
                  size: 12,
                  weight: FontWeight.w700,
                  color: SwissColors.dangerRose,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(OrderModel order) {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
