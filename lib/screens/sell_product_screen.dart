import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';
import '../widgets/geospatial_map_widget.dart';
import 'auth_screen.dart';

/// ============================================================================
/// SELL PRODUCT SCREEN (FORMULIR PASANG IKLAN BARANG KOS TERVERIFIKASI)
/// ============================================================================
class SellProductScreen extends StatefulWidget {
  final CampusTradeState appState;

  const SellProductScreen({super.key, required this.appState});

  @override
  State<SellProductScreen> createState() => _SellProductScreenState();
}

class _SellProductScreenState extends State<SellProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _origPriceCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _photoUrlCtrl = TextEditingController();

  String _selectedCategory = 'Perabotan Kos';
  String _selectedCondition =
      'Mulus Terawat (Baret Halus Normal, Fungsi 100%) - 85%';
  String _selectedDelivery = 'semua';
  late String _selectedCodSpot;
  double _latitude = -0.9575;
  double _longitude = 100.3972;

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

  static const List<String> _conditions = [
    'Seperti Baru (Pemakaian < 1 Bulan)',
    'Mulus Terawat (Baret Halus Normal, Fungsi 100%) - 85%',
    'Layak Pakai Standar Mahasiswa (Fungsi Normal) - 70%',
    'Minus Estetika/Fisik (Fungsi Utama Tetap Jalan) - 50%',
  ];

  static const List<Map<String, String>> _samplePresets = [
    {
      'title': 'Kasur Busa Inoac Tebal 15cm',
      'category': 'Perabotan Kos',
      'price': '250000',
      'orig': '450000'
    },
    {
      'title': 'Dispenser Miyako Panas & Normal',
      'category': 'Elektronik Kos',
      'price': '95000',
      'orig': '160000'
    },
    {
      'title': 'Meja Belajar Lipat Kayu Kokoh',
      'category': 'Perabotan Kos',
      'price': '65000',
      'orig': '120000'
    },
    {
      'title': 'Kipas Angin Cosmos 16 Inch',
      'category': 'Elektronik Kos',
      'price': '135000',
      'orig': '220000'
    },
    {
      'title': 'Helm KYT DJ Maru Size L SNI',
      'category': 'Kendaraan & Aksesoris',
      'price': '180000',
      'orig': '320000'
    },
    {
      'title': 'Buku Algoritma & Pemrograman C++',
      'category': 'Buku & Modul Kuliah',
      'price': '35000',
      'orig': '75000'
    },
  ];

  @override
  void initState() {
    super.initState();
    final spots = widget.appState.activeCodSpots;
    if (spots.isNotEmpty) {
      _selectedCodSpot = spots.first.namaTitik;
      _latitude = spots.first.latitude;
      _longitude = spots.first.longitude;
    } else {
      _selectedCodSpot = 'Lobi UPI Convention Center (UCC)';
    }
    _priceCtrl.addListener(() => setState(() {}));
    _origPriceCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _origPriceCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _photoUrlCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(Map<String, String> p) {
    setState(() {
      _titleCtrl.text = p['title']!;
      _selectedCategory = p['category']!;
      _priceCtrl.text = p['price']!;
      _origPriceCtrl.text = p['orig']!;
    });
  }

  void _submitForm() {
    if (!widget.appState.canSellProduct) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: SwissColors.dangerRose,
          content: Text(
            'Hanya akun mahasiswa terverifikasi KTM yang dapat menerbitkan iklan.',
          ),
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final int price =
        int.tryParse(_priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final int? origPrice = int.tryParse(
        _origPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''));

    final String? err = widget.appState.createProductListing(
      namaBarang: _titleCtrl.text.trim(),
      kategori: _selectedCategory,
      harga: price,
      hargaAsli: origPrice,
      kondisi: _selectedCondition,
      lokasiKos: _locationCtrl.text.trim(),
      titikCod: _selectedCodSpot,
      latitude: _latitude,
      longitude: _longitude,
      metodePengiriman: _selectedDelivery,
      deskripsi: _descCtrl.text.trim(),
      fotoUrl: _photoUrlCtrl.text.trim(),
    );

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
        content: Text(
          widget.appState.flashSuccess ??
              'Iklan berhasil diajukan ke antrean QC Admin.',
        ),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;
    final bool canSell = widget.appState.canSellProduct;

    final int price =
        int.tryParse(_priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final int origPrice =
        int.tryParse(_origPriceCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
    final int fee =
        widget.appState.calculateAdminFeeForProduct(_selectedCategory, price);
    final int netIncome = price > fee ? price - fee : 0;

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          'Pasang Iklan Barang Kos',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      bottomNavigationBar: !canSell
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: SwissColors.canvasPure,
                border:
                    Border(top: BorderSide(color: SwissColors.borderHairline)),
              ),
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitForm,
                        icon: const Icon(Icons.cloud_upload_outlined, size: 19),
                        label: const Text('Ajukan Iklan ke Kurasi QC'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      body: SafeArea(
        top: false,
        child: !canSell
            ? _buildLockedSellState()
            : SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 24 : 16,
                  vertical: 18,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 780),
                    child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPresetChipsSection(),
                      const SizedBox(height: 16),
                      _buildCardSection(
                        title: '1. INFORMASI & FOTO BARANG',
                        children: [
                          _buildLabel('Nama / Judul Barang *'),
                          TextFormField(
                            controller: _titleCtrl,
                            decoration: const InputDecoration(
                              hintText:
                                  'Contoh: Kasur Busa Inoac Single 90x200',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().length < 4)
                                    ? 'Nama barang minimal 4 karakter'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Kategori Barang *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            isExpanded: true,
                            items: _categories
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCategory = val);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Kondisi Fisik Barang *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCondition,
                            isExpanded: true,
                            items: _conditions
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      c,
                                      overflow: TextOverflow.ellipsis,
                                      style: SwissTheme.sans(
                                        size: 12,
                                        color: SwissColors.inkPrimary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCondition = val);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('URL Foto Barang (Opsional)'),
                          TextFormField(
                            controller: _photoUrlCtrl,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              hintText: 'https://contoh-url-foto-barang.jpg',
                              prefixIcon: Icon(Icons.image_outlined, size: 18),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Deskripsi Lengkap & Kelengkapan *'),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'Tulis kondisi pemakaian jujur, kelengkapan unit, dan alasan dijual...',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().length < 10)
                                    ? 'Deskripsi minimal 10 karakter'
                                    : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildCardSection(
                        title: '2. HARGA JUAL',
                        children: [
                          SwissFormRow(
                            first: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Harga Jual (Rp) *'),
                                TextFormField(
                                  controller: _priceCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: '150000',
                                    prefixText: 'Rp ',
                                  ),
                                  validator: (val) {
                                    final num = int.tryParse(val?.replaceAll(
                                            RegExp(r'[^0-9]'), '') ??
                                        '');
                                    if (num == null || num < 5000) {
                                      return 'Minimal Rp 5.000';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                            second: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Harga Beli Baru (Opsional)'),
                                TextFormField(
                                  controller: _origPriceCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    hintText: '300000',
                                    prefixText: 'Rp ',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (origPrice > price && price > 0) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: SwissColors.emerald50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Pembeli hemat ${((1 - (price / origPrice)) * 100).round()}% dibanding harga beli baru.',
                                style: SwissTheme.mono(
                                  size: 10.5,
                                  weight: FontWeight.w700,
                                  color: SwissColors.verifiedEmerald,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildCardSection(
                        title: '3. LOKASI KOS, PINPOINT KOORDINAT & COD',
                        children: [
                          _buildLabel('Nama Kos / Patokan Lokasi *'),
                          TextFormField(
                            controller: _locationCtrl,
                            decoration: const InputDecoration(
                              hintText:
                                  'Contoh: Kos Melati, Gg. Kancil Jl. Raya Lubuk Begalung',
                            ),
                            validator: (val) =>
                                (val == null || val.trim().length < 4)
                                    ? 'Nama atau lokasi kos wajib diisi'
                                    : null,
                          ),
                          const SizedBox(height: 14),
                          _buildLabel(
                            'Titik Koordinat Kos (${ProductModel.calculateDistance(ProductModel.campusLat, ProductModel.campusLng, _latitude, _longitude)} km dari Kampus)',
                          ),
                          PinpointPickerMap(
                            latitude: _latitude,
                            longitude: _longitude,
                            onLocationChanged: (lat, lng) {
                              setState(() {
                                _latitude = lat;
                                _longitude = lng;
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Titik Temu COD Utama *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCodSpot,
                            isExpanded: true,
                            items: widget.appState.activeCodSpots
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s.namaTitik,
                                    child: Text(
                                      s.namaTitik,
                                      overflow: TextOverflow.ellipsis,
                                      style: SwissTheme.sans(
                                        size: 12,
                                        color: SwissColors.inkPrimary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCodSpot = val);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          _buildLabel('Opsi Penyerahan yang Dilayani *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedDelivery,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                value: 'semua',
                                child: Text(
                                    'Bisa Jemput COD Kampus atau Diantar Kurir'),
                              ),
                              DropdownMenuItem(
                                value: 'jemput_mandiri',
                                child: Text(
                                    'Khusus Jemput Mandiri di Titik COD Kampus'),
                              ),
                              DropdownMenuItem(
                                value: 'kurir_admin',
                                child:
                                    Text('Khusus Diantar Kurir Mahasiswa ke Kos'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedDelivery = val);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: SwissColors.escrowBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: SwissColors.escrowBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ESTIMASI PENCAIRAN REKBER PENJUAL',
                              style: SwissTheme.mono(
                                size: 10.5,
                                weight: FontWeight.w700,
                                color: SwissColors.escrowIndigo,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Harga Jual Barang',
                                    style: SwissTheme.sans(size: 12)),
                                Text(
                                  SwissTheme.formatRupiah(price),
                                  style: SwissTheme.mono(
                                    size: 12,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Biaya Layanan Rekber (ditanggung pembeli)',
                                    style: SwissTheme.sans(size: 12)),
                                Text(
                                  '+ ${SwissTheme.formatRupiah(fee)}',
                                  style: SwissTheme.mono(
                                    size: 12,
                                    color: SwissColors.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(
                                color: SwissColors.borderHairline, height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Dana Bersih Diterima Penjual',
                                  style: SwissTheme.display(
                                    size: 13,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  SwissTheme.formatRupiah(
                                      price > 0 ? price : netIncome),
                                  style: SwissTheme.display(
                                    size: 15,
                                    weight: FontWeight.w900,
                                    color: SwissColors.verifiedEmerald,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildLockedSellState() {
    final user = widget.appState.currentUser;
    final bool notLoggedIn = user == null;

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
                  Icons.lock_outline,
                  size: 38,
                  color: SwissColors.rauschCoral,
                ),
                const SizedBox(height: 14),
                Text(
                  notLoggedIn
                      ? 'Masuk Akun untuk Memasang Iklan'
                      : 'Menunggu Verifikasi KTM Mahasiswa',
                  textAlign: TextAlign.center,
                  style: SwissTheme.display(size: 16, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  notLoggedIn
                      ? 'Pengunjung tanpa login hanya dapat melihat katalog. Masuk menggunakan akun mahasiswa terverifikasi untuk menjual barang kos.'
                      : 'Akun @${user.username} belum disetujui KTM oleh Admin sehingga fitur pasang iklan masih dikunci.',
                  textAlign: TextAlign.center,
                  style: SwissTheme.sans(
                    size: 12,
                    height: 1.45,
                    color: SwissColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                if (notLoggedIn)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => AuthScreen(
                              appState: widget.appState,
                              redirectReason:
                                  'Masuk akun mahasiswa terverifikasi untuk memasang iklan barang.',
                            ),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                      icon: const Icon(Icons.login, size: 18),
                      label: const Text('Masuk Akun Mahasiswa'),
                    ),
                  )
                else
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

  Widget _buildPresetChipsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SwissColors.canvasPure,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SwissColors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ISIAN CEPAT CONTOH BARANG KOS',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _samplePresets.map((preset) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    backgroundColor: const Color(0xFFF1F5F9),
                    label: Text(
                      preset['title']!,
                      style: SwissTheme.sans(
                        size: 11,
                        weight: FontWeight.w600,
                        color: SwissColors.inkPrimary,
                      ),
                    ),
                    onPressed: () => _applyPreset(preset),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSection({
    required String title,
    required List<Widget> children,
  }) {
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
            title,
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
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
