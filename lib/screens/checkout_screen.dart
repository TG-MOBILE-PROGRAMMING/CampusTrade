import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';
import '../widgets/product_image_box.dart';
import 'auth_screen.dart';
import 'order_detail_screen.dart';

/// ============================================================================
/// CHECKOUT SCREEN (HALAMAN CHECKOUT ONLINE SHOP CAMPUSTRADE)
/// ============================================================================
/// Menampilkan alur checkout lengkap layaknya online shop:
/// 1. Data penerima mahasiswa & kontak WhatsApp
/// 2. Daftar barang & pemilihan metode penyerahan per barang (COD Kampus / Kurir Kos)
/// 3. Titik COD resmi / Alamat lengkap pengantaran kos + jadwal serah terima
/// 4. Pilihan metode pembayaran Rekber CampusTrade
/// 5. Ringkasan tagihan transparan & pembuatan pesanan resmi
class CheckoutScreen extends StatefulWidget {
  final CampusTradeState appState;
  final List<ProductModel> items;
  final String? initialDeliveryMethod;

  const CheckoutScreen({
    super.key,
    required this.appState,
    required this.items,
    this.initialDeliveryMethod,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _recipientNameCtrl = TextEditingController();
  final TextEditingController _recipientPhoneCtrl = TextEditingController();
  final TextEditingController _deliveryAddressCtrl = TextEditingController();
  final TextEditingController _buyerNoteCtrl = TextEditingController();

  final Map<int, String> _deliveryByProduct = {};
  late String _selectedCodSpot;
  String _selectedSchedule = 'Sore Selesai Kuliah (16.00 - 17.30 WIB)';
  String _paymentMethod = 'rekber_transfer';
  bool _isSubmitting = false;

  static const List<String> _schedules = [
    'Pagi Sebelum Kuliah (08.30 - 10.00 WIB)',
    'Istirahat Siang (12.00 - 13.30 WIB)',
    'Sore Selesai Kuliah (16.00 - 17.30 WIB)',
  ];

  @override
  void initState() {
    super.initState();
    _hydrateFromUserAndItems();
  }

  void _hydrateFromUserAndItems() {
    final UserModel? user = widget.appState.currentUser;
    if (user != null) {
      _recipientNameCtrl.text = user.nama;
      _recipientPhoneCtrl.text = user.whatsapp;
    }

    final spots = widget.appState.activeCodSpots;
    if (widget.items.isNotEmpty &&
        spots.any((s) => s.namaTitik == widget.items.first.titikCod)) {
      _selectedCodSpot = widget.items.first.titikCod;
    } else if (spots.isNotEmpty) {
      _selectedCodSpot = spots.first.namaTitik;
    } else {
      _selectedCodSpot = 'Lobi UPI Convention Center (UCC)';
    }

    for (final p in widget.items) {
      if (widget.initialDeliveryMethod != null) {
        if (widget.initialDeliveryMethod == 'antar_admin' && p.allowsCourier) {
          _deliveryByProduct[p.id] = 'antar_admin';
        } else if (widget.initialDeliveryMethod == 'jemput_admin' &&
            p.allowsPickup) {
          _deliveryByProduct[p.id] = 'jemput_admin';
        } else {
          _deliveryByProduct[p.id] =
              p.allowsPickup ? 'jemput_admin' : 'antar_admin';
        }
      } else {
        _deliveryByProduct[p.id] =
            p.allowsPickup ? 'jemput_admin' : 'antar_admin';
      }
    }
  }

  @override
  void dispose() {
    _recipientNameCtrl.dispose();
    _recipientPhoneCtrl.dispose();
    _deliveryAddressCtrl.dispose();
    _buyerNoteCtrl.dispose();
    super.dispose();
  }

  bool get _hasAnyCourierDelivery =>
      widget.items.any((p) => _deliveryByProduct[p.id] == 'antar_admin');

  bool get _hasAnyCampusPickup =>
      widget.items.any((p) => _deliveryByProduct[p.id] == 'jemput_admin');

  int _shippingForProduct(ProductModel p) {
    final String method = _deliveryByProduct[p.id] ?? 'jemput_admin';
    if (method != 'antar_admin') return 0;
    return p.biayaOngkir > 0
        ? p.biayaOngkir
        : widget.appState.calculateShippingFee(p.kategori, p.distanceToCampusKm);
  }

  int get _subtotalHarga =>
      widget.items.fold(0, (sum, p) => sum + p.harga);

  int get _totalFeeAdmin =>
      widget.items.fold(0, (sum, p) => sum + p.biayaVerifikasi);

  int get _totalOngkir =>
      widget.items.fold(0, (sum, p) => sum + _shippingForProduct(p));

  int get _grandTotal => _subtotalHarga + _totalFeeAdmin + _totalOngkir;

  void _setProductDelivery(ProductModel p, String method) {
    setState(() {
      _deliveryByProduct[p.id] = method;
      if (_hasAnyCourierDelivery && _paymentMethod == 'cod_tunai_pos') {
        _paymentMethod = 'rekber_transfer';
      }
    });
  }

  Future<void> _submitCheckout() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(
              'Lengkapi data penerima dan alamat penyerahan sebelum membuat pesanan.'),
        ),
      );
      return;
    }

    final String? accessError =
        widget.appState.validateCheckoutAccess(widget.items);
    if (accessError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(accessError),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final List<OrderModel> created = widget.appState.submitCheckout(
      items: widget.items,
      deliveryMethodsByProduct: _deliveryByProduct,
      metodePembayaran: _paymentMethod,
      selectedCodSpot: _selectedCodSpot,
      alamatAntar: _hasAnyCourierDelivery ? _deliveryAddressCtrl.text : null,
      jadwalSerahTerima: _selectedSchedule,
      namaPenerima: _recipientNameCtrl.text,
      kontakPenerima: _recipientPhoneCtrl.text,
      catatanPembeli: _buyerNoteCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (created.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(
            widget.appState.flashError ??
                'Pesanan tidak dapat diproses. Periksa kembali status akun Anda.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      SwissPageRoute(
        style: SwissRouteStyle.scaleFade,
        builder: (_) => OrderDetailScreen(
          appState: widget.appState,
          orderId: created.first.id,
          additionalOrderIds:
              created.length > 1 ? created.skip(1).map((o) => o.id).toList() : const [],
          fromCheckout: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final bool isTablet = screenWidth >= 640 && screenWidth < 960;

    if (!widget.appState.isLoggedIn) {
      return Scaffold(
        backgroundColor: SwissColors.canvasWarm,
        appBar: AppBar(
          backgroundColor: SwissColors.canvasPure,
          elevation: 0,
          title: Text(
            'Checkout Pesanan',
            style: SwissTheme.display(size: 16, weight: FontWeight.w700),
          ),
        ),
        body: _buildGuestBlockedView(),
      );
    }

    final String? validationIssue =
        widget.appState.validateCheckoutAccess(widget.items);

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
          'Checkout Pesanan (${widget.items.length} Barang)',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
      ),
      bottomNavigationBar: (isDesktop || validationIssue != null)
          ? null
          : _buildMobileBottomCheckoutBar(),
      body: SafeArea(
        top: false,
        child: validationIssue != null
            ? _buildCheckoutErrorState(validationIssue)
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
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
                                  child: _buildMainFormColumn(),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  flex: 2,
                                  child:
                                      _buildPaymentSummaryCard(showButton: true),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildMainFormColumn(),
                                const SizedBox(height: 16),
                                _buildPaymentSummaryCard(showButton: false),
                                const SizedBox(height: 24),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildGuestBlockedView() {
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
                const Icon(
                  Icons.lock_person_outlined,
                  size: 40,
                  color: SwissColors.rauschCoral,
                ),
                const SizedBox(height: 14),
                Text(
                  'Transaksi Hanya untuk Pengguna Login',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Silakan masuk menggunakan akun mahasiswa Anda terlebih dahulu untuk melanjutkan ke halaman Checkout.',
                  textAlign: TextAlign.center,
                  style: SwissTheme.sans(
                    size: 12,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final bool? ok = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => AuthScreen(
                            appState: widget.appState,
                            redirectReason:
                                'Masuk akun untuk melanjutkan Checkout pesanan Anda.',
                          ),
                        ),
                      );
                      if (ok == true && mounted) {
                        setState(_hydrateFromUserAndItems);
                      }
                    },
                    icon: const Icon(Icons.login, size: 18),
                    label: const Text('Masuk Akun Sekarang'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckoutErrorState(String message) {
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
                const Icon(
                  Icons.error_outline,
                  size: 40,
                  color: SwissColors.dangerRose,
                ),
                const SizedBox(height: 12),
                Text(
                  'Tidak Dapat Melanjutkan Checkout',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: SwissTheme.sans(
                    size: 12,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainFormColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildStepProgressBanner(),
        const SizedBox(height: 16),
        _buildRecipientSection(),
        const SizedBox(height: 16),
        _buildOrderItemsSection(),
        const SizedBox(height: 16),
        _buildHandoverLocationSection(),
        const SizedBox(height: 16),
        _buildPaymentMethodSection(),
      ],
    );
  }

  Widget _buildStepProgressBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SwissColors.escrowBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SwissColors.escrowBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 20,
            color: SwissColors.escrowIndigo,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Perlindungan Rekber CampusTrade: Dana baru diteruskan ke penjual setelah barang Anda periksa dan terima.',
              style: SwissTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: SwissColors.inkPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientSection() {
    final UserModel? user = widget.appState.currentUser;
    return _buildSectionCard(
      stepNumber: '1',
      title: 'DATA PEMBELI & KONTAK PENERIMA',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.badge_outlined,
                    size: 16,
                    color: SwissColors.inkPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Akun Pemesan: @${user.username} • NIM: ${user.nim}',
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
            const SizedBox(height: 14),
          ],
          SwissFormRow(
            first: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Nama Lengkap Penerima *'),
                TextFormField(
                  controller: _recipientNameCtrl,
                  style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nama penerima barang',
                    prefixIcon: Icon(Icons.person_outline, size: 18),
                  ),
                  validator: (val) => (val == null || val.trim().length < 3)
                      ? 'Nama penerima minimal 3 karakter'
                      : null,
                ),
              ],
            ),
            second: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Nomor WhatsApp Penerima *'),
                TextFormField(
                  controller: _recipientPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
                  decoration: const InputDecoration(
                    hintText: 'Contoh: 081234567890',
                    prefixIcon: Icon(Icons.phone_outlined, size: 18),
                  ),
                  validator: (val) {
                    final digits =
                        (val ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    if (digits.length < 10) {
                      return 'Masukkan nomor WhatsApp valid (min. 10 digit)';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemsSection() {
    return _buildSectionCard(
      stepNumber: '2',
      title: 'DAFTAR BARANG & OPSI PENYERAHAN',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...widget.items.asMap().entries.map((entry) {
            final int idx = entry.key;
            final ProductModel p = entry.value;
            final String chosenMethod =
                _deliveryByProduct[p.id] ?? 'jemput_admin';
            final int itemOngkir = _shippingForProduct(p);

            return Padding(
              padding: EdgeInsets.only(
                  bottom: idx < widget.items.length - 1 ? 16 : 0),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SwissColors.canvasWarm,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SwissColors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductImageBox(
                          imageUrl: p.foto,
                          productName: p.namaBarang,
                          category: p.kategori,
                          width: 68,
                          height: 68,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.namaBarang,
                                style: SwissTheme.display(
                                  size: 13.5,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Penjual: ${p.namaPenjual} (${p.lokasiKos} • ${p.distanceToCampusKm} km)',
                                style: SwissTheme.sans(
                                  size: 11,
                                  color: SwissColors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 10,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    SwissTheme.formatRupiah(p.harga),
                                    style: SwissTheme.display(
                                      size: 14.5,
                                      weight: FontWeight.w900,
                                      color: SwissColors.rauschCoral,
                                    ),
                                  ),
                                  Text(
                                    'Fee QC & Rekber: ${SwissTheme.formatRupiah(p.biayaVerifikasi)}',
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
                    const SizedBox(height: 12),
                    Text(
                      'Pilih Metode Penyerahan Barang:',
                      style: SwissTheme.sans(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: SwissColors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (p.allowsPickup)
                      _buildDeliveryOptionTile(
                        selected: chosenMethod == 'jemput_admin',
                        title: 'Jemput Mandiri di Titik COD Kampus',
                        subtitle:
                            'Serah terima didampingi tim QC di titik resmi kampus',
                        trailingPrice: 'GRATIS',
                        trailingColor: SwissColors.verifiedEmerald,
                        onTap: () => _setProductDelivery(p, 'jemput_admin'),
                      ),
                    if (p.allowsPickup && p.allowsCourier)
                      const SizedBox(height: 8),
                    if (p.allowsCourier)
                      _buildDeliveryOptionTile(
                        selected: chosenMethod == 'antar_admin',
                        title: 'Diantar Kurir Mahasiswa ke Kos',
                        subtitle:
                            'Diantar langsung ke alamat kos Anda setelah lolos QC',
                        trailingPrice: SwissTheme.formatRupiah(
                          p.biayaOngkir > 0
                              ? p.biayaOngkir
                              : widget.appState.calculateShippingFee(
                                  p.kategori,
                                  p.distanceToCampusKm,
                                ),
                        ),
                        trailingColor: SwissColors.inkPrimary,
                        onTap: () => _setProductDelivery(p, 'antar_admin'),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Catatan: Penjual barang ini hanya melayani serah terima langsung di Titik COD Kampus.',
                          style: SwissTheme.sans(
                            size: 11,
                            color: SwissColors.inkSecondary,
                          ),
                        ),
                      ),
                    SwissAnimatedExpand(
                      show: chosenMethod == 'antar_admin',
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Ongkir kurir unit ini: ${SwissTheme.formatRupiah(itemOngkir)}',
                          style: SwissTheme.mono(
                            size: 10,
                            weight: FontWeight.w700,
                            color: SwissColors.escrowIndigo,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDeliveryOptionTile({
    required bool selected,
    required String title,
    required String subtitle,
    required String trailingPrice,
    required Color trailingColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: SwissMotion.duration(context, SwissMotion.fast),
        curve: SwissMotion.curveOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFECFDF5) : SwissColors.canvasPure,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? SwissColors.verifiedEmerald
                : SwissColors.controlBorder,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 19,
              color: selected
                  ? SwissColors.verifiedEmerald
                  : SwissColors.inkSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SwissTheme.display(
                      size: 12,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: SwissTheme.sans(
                      size: 11,
                      color: SwissColors.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailingPrice,
              style: SwissTheme.mono(
                size: 11,
                weight: FontWeight.w700,
                color: trailingColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandoverLocationSection() {
    final List<CodSpotModel> spots = widget.appState.activeCodSpots;
    CodSpotModel? activeSpot;
    for (final s in spots) {
      if (s.namaTitik == _selectedCodSpot) {
        activeSpot = s;
        break;
      }
    }

    return _buildSectionCard(
      stepNumber: '3',
      title: 'TITIK SERAH TERIMA, ALAMAT KOS & JADWAL',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwissAnimatedExpand(
            show: _hasAnyCampusPickup,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Titik Temu COD Resmi Kampus UPI YPTK *'),
                DropdownButtonFormField<String>(
                  initialValue: spots.any((s) => s.namaTitik == _selectedCodSpot)
                      ? _selectedCodSpot
                      : (spots.isNotEmpty ? spots.first.namaTitik : null),
                  isExpanded: true,
                  items: spots
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.namaTitik,
                          child: Text(
                            s.namaTitik,
                            overflow: TextOverflow.ellipsis,
                            style: SwissTheme.sans(
                              size: 12.5,
                              color: SwissColors.inkPrimary,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedCodSpot = val);
                  },
                ),
                if (activeSpot != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    '${activeSpot.categoryTag}: ${activeSpot.deskripsi}',
                    style: SwissTheme.sans(
                      size: 11,
                      color: SwissColors.inkSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
              ],
            ),
          ),
          SwissAnimatedExpand(
            show: _hasAnyCourierDelivery,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldLabel('Alamat Lengkap Kos Tujuan & Patokan Kurir *'),
                TextFormField(
                  controller: _deliveryAddressCtrl,
                  maxLines: 2,
                  style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
                  decoration: const InputDecoration(
                    hintText:
                        'Contoh: Kos Putri Melati Kamar A3, Gg. Kancil Lubuk Begalung (Dekat Masjid)',
                  ),
                  validator: (val) {
                    if (!_hasAnyCourierDelivery) return null;
                    if (val == null || val.trim().length < 10) {
                      return 'Tulis alamat lengkap kos & patokan minimal 10 karakter untuk kurir';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
          _buildFieldLabel('Jadwal Serah Terima / Pengantaran *'),
          DropdownButtonFormField<String>(
            initialValue: _selectedSchedule,
            isExpanded: true,
            items: _schedules
                .map(
                  (j) => DropdownMenuItem(
                    value: j,
                    child: Text(
                      j,
                      style: SwissTheme.sans(
                        size: 12.5,
                        color: SwissColors.inkPrimary,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedSchedule = val);
            },
          ),
          const SizedBox(height: 14),
          _buildFieldLabel('Catatan untuk Penjual / Admin QC (Opsional)'),
          TextFormField(
            controller: _buyerNoteCtrl,
            maxLines: 2,
            style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
            decoration: const InputDecoration(
              hintText:
                  'Contoh: Tolong dites nyala di stopkontak kampus sebelum diserahkan',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    final String bankName =
        widget.appState.platformSettings['nama_bank'] ?? 'Bank Nagari / BSI';
    final String rekNo =
        widget.appState.platformSettings['nomor_rekening'] ?? '2100.0210.88888-9';

    return _buildSectionCard(
      stepNumber: '4',
      title: 'METODE PEMBAYARAN REKBER',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPaymentOptionCard(
            value: 'rekber_transfer',
            icon: Icons.account_balance_outlined,
            title: 'Transfer Bank Rekber ($bankName)',
            subtitle:
                'No. Rek $rekNo • Dana ditahan di Rekber hingga barang diterima',
            enabled: true,
          ),
          const SizedBox(height: 10),
          _buildPaymentOptionCard(
            value: 'rekber_qris',
            icon: Icons.qr_code_2_outlined,
            title: 'QRIS & E-Wallet Rekber (DANA / GoPay / OVO)',
            subtitle:
                'Pembayaran instan ke akun Rekber CampusTrade tanpa biaya admin bank',
            enabled: true,
          ),
          const SizedBox(height: 10),
          _buildPaymentOptionCard(
            value: 'cod_tunai_pos',
            icon: Icons.payments_outlined,
            title: 'Tunai Terverifikasi di Pos Rekber Kampus',
            subtitle: _hasAnyCourierDelivery
                ? 'Tidak tersedia untuk pengantaran kurir ke kos (gunakan Transfer/QRIS Rekber)'
                : 'Bayar tunai didampingi petugas verifikator di titik COD kampus',
            enabled: !_hasAnyCourierDelivery,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOptionCard({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool enabled,
  }) {
    final bool selected = _paymentMethod == value && enabled;

    return InkWell(
      onTap: enabled ? () => setState(() => _paymentMethod = value) : null,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedOpacity(
        duration: SwissMotion.duration(context, SwissMotion.fast),
        opacity: enabled ? 1.0 : 0.55,
        child: AnimatedContainer(
          duration: SwissMotion.duration(context, SwissMotion.fast),
          curve: SwissMotion.curveOut,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? SwissColors.indigo50 : SwissColors.canvasPure,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? SwissColors.escrowIndigo
                  : SwissColors.controlBorder,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: selected
                    ? SwissColors.escrowIndigo
                    : SwissColors.inkSecondary,
              ),
              const SizedBox(width: 12),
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
                        color: SwissColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                size: 20,
                color: selected
                    ? SwissColors.escrowIndigo
                    : SwissColors.inkSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentSummaryCard({required bool showButton}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'RINCIAN PEMBAYARAN',
            style: SwissTheme.mono(
              size: 10.5,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          _buildReceiptRow(
            'Subtotal Harga Barang (${widget.items.length} unit)',
            SwissTheme.formatRupiah(_subtotalHarga),
          ),
          const SizedBox(height: 8),
          _buildReceiptRow(
            'Biaya Verifikasi Fisik & Rekber',
            SwissTheme.formatRupiah(_totalFeeAdmin),
          ),
          const SizedBox(height: 8),
          _buildReceiptRow(
            'Total Ongkos Kirim Kurir',
            _totalOngkir == 0
                ? 'Rp 0 (COD Kampus)'
                : SwissTheme.formatRupiah(_totalOngkir),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: SwissColors.borderHairline),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Total Tagihan',
                style: SwissTheme.display(size: 14, weight: FontWeight.w800),
              ),
              SwissAnimatedRupiah(
                amount: _grandTotal,
                style: SwissTheme.display(
                  size: 18,
                  weight: FontWeight.w900,
                  color: SwissColors.rauschCoral,
                ),
              ),
            ],
          ),
          if (showButton) ...[
            const SizedBox(height: 18),
            SwissPressScale(
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitCheckout,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(
                  _isSubmitting
                      ? 'Memproses Pesanan...'
                      : 'Buat Pesanan Sekarang',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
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

  Widget _buildMobileBottomCheckoutBar() {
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
                    'Total Tagihan',
                    style: SwissTheme.sans(
                      size: 11,
                      color: SwissColors.inkSecondary,
                    ),
                  ),
                  SwissAnimatedRupiah(
                    amount: _grandTotal,
                    style: SwissTheme.display(
                      size: 16.5,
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
                onPressed: _isSubmitting ? null : _submitCheckout,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: Text(
                  _isSubmitting ? 'Memproses...' : 'Buat Pesanan',
                ),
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

  Widget _buildSectionCard({
    required String stepNumber,
    required String title,
    required Widget child,
  }) {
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
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SwissColors.inkPrimary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  stepNumber,
                  style: SwissTheme.mono(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: SwissTheme.mono(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: SwissColors.inkPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: SwissTheme.sans(
          size: 12,
          weight: FontWeight.w600,
          color: SwissColors.inkPrimary,
        ),
      ),
    );
  }
}
