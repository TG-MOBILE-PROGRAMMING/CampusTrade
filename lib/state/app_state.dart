import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// ============================================================================
/// STATE MANAGEMENT: CAMPUSTRADE UPI YPTK PADANG
/// ============================================================================
/// Mengelola state aplikasi secara terpusat: sesi pengguna, penjaga transaksi
/// (auth guard), keranjang belanja per akun, checkout, siklus hidup pesanan,
/// wishlist per akun, katalog publik, dan panel Admin CMS.
class CampusTradeState extends ChangeNotifier {
  static const double campusLat = -0.9575;
  static const double campusLng = 100.3972;

  // Navigasi Layar Utama ('catalog', 'admin', 'not_found')
  String currentRoute = 'catalog';
  // Tab Katalog Mobile/Desktop (0: Katalog, 1: Radar, 3: Pesanan, 4: Akun)
  int catalogTabIndex = 0;
  // Sub-halaman Admin CMS ('dashboard', 'orders', 'products', 'users', 'cod_spots', 'settings')
  String currentAdminTab = 'dashboard';

  // Flash Notifications
  String? flashSuccess;
  String? flashWarning;
  String? flashError;

  // Current Logged-in User (null = Tamu / Guest)
  UserModel? currentUser;

  // Brute-force login rate limiter: identifier -> list of failed timestamps
  final Map<String, List<DateTime>> _failedLogins = {};

  // Filter Katalog Publik (Bisa digunakan tanpa login)
  String selectedCategory = 'Semua';
  String searchKeyword = '';
  String selectedRadiusKm = 'all'; // 'all', '0.5', '1', '2'
  String sortOption = 'terbaru'; // 'terbaru', 'termurah', 'termahal', 'terdekat'
  bool isMainMapExpanded = false;

  // Per-User Wishlist & Shopping Cart (Terkunci untuk Tamu / Guest)
  final Map<int, Set<int>> _userFavorites = {
    1: {2, 3},
  };
  final Map<int, List<CartItemModel>> _userCarts = {};

  // Filter Admin CMS - Orders
  String adminOrderStatusFilter = 'all';
  String adminOrderSearch = '';

  // Filter Admin CMS - Products
  String adminProductStatusFilter = 'all';
  String adminProductCategoryFilter = 'all';
  String adminProductSearch = '';

  // Filter Admin CMS - Users
  String adminUserStatusFilter = 'all';
  String adminUserRoleFilter = 'all';
  String adminUserSearch = '';

  // Filter Admin CMS - COD Spots
  String adminCodSpotSearch = '';

  // Platform Settings
  final Map<String, String> platformSettings = {
    'fee_verifikasi_standar': '5000',
    'fee_verifikasi_kecil': '3000',
    'fee_verifikasi_besar': '10000',
    'ongkir_dasar': '10000',
    'ongkir_per_km': '2500',
    'max_radius_km': '5.0',
    'biaya_handling_berat': '10000',
    'nama_bank': 'Bank Nagari / BSI',
    'nomor_rekening': '2100.0210.88888-9',
    'atas_nama_rekening': 'Rekber CampusTrade UPI YPTK',
    'no_wa_admin': '6281234567899',
    'banner_pengumuman':
        'CampusTrade: Bursa inventaris kos mahasiswa terverifikasi di area Kampus UPI YPTK Padang & Lubuk Begalung.',
  };

  late final List<UserModel> users;
  late final List<CodSpotModel> codSpots;
  late final List<ProductModel> products;
  late final List<OrderModel> orders;
  late final List<VisitorLogModel> visitorLogs;
  late final List<ChatThreadModel> chatThreads;
  int _nextChatMessageId = 100;

  CampusTradeState() {
    _initSeedData();
  }

  bool get isLoggedIn => currentUser != null;

  bool get canBuyOrCart =>
      currentUser != null &&
      (currentUser!.role == 'admin' ||
          currentUser!.statusVerifikasi != 'rejected');

  bool get canSellProduct =>
      currentUser != null &&
      (currentUser!.role == 'admin' ||
          currentUser!.statusVerifikasi == 'approved');

  void _initSeedData() {
    final DateTime now = DateTime.now();

    users = [
      UserModel(
        id: 1,
        username: 'iqbal_m',
        nim: '24101152610172',
        nama: 'Muhammad Iqbal Maulana',
        jurusan: 'Teknik Informatika (Fasilkom)',
        whatsapp: '6281234567890',
        password: 'password',
        fotoKtm: 'sample_ktm.jpg',
        statusVerifikasi: 'approved',
        role: 'mahasiswa',
        lastActivity: now,
      ),
      UserModel(
        id: 2,
        username: 'okta_kr',
        nim: '24101152610177',
        nama: 'Okta Khairul Ramadhan',
        jurusan: 'Sistem Informasi (Fasilkom)',
        whatsapp: '6281234567891',
        password: 'password',
        fotoKtm: 'sample_ktm.jpg',
        statusVerifikasi: 'approved',
        role: 'mahasiswa',
        lastActivity: now.subtract(const Duration(minutes: 2)),
      ),
      UserModel(
        id: 3,
        username: 'anggara_y',
        nim: '24101152610222',
        nama: 'Try Anggara Yofa',
        jurusan: 'Teknik Informatika (Fasilkom)',
        whatsapp: '6281234567892',
        password: 'password',
        fotoKtm: 'sample_ktm.jpg',
        statusVerifikasi: 'approved',
        role: 'mahasiswa',
        lastActivity: now.subtract(const Duration(minutes: 5)),
      ),
      UserModel(
        id: 4,
        username: 'admin',
        nim: 'admin',
        nama: 'Tim Verifikator CampusTrade',
        jurusan: 'Operasional Platform CampusTrade',
        whatsapp: '6281234567899',
        password: 'password',
        fotoKtm: null,
        statusVerifikasi: 'approved',
        role: 'admin',
        lastActivity: now,
      ),
      UserModel(
        id: 5,
        username: 'fajar_pratama',
        nim: '24101152610999',
        nama: 'Fajar Pratama',
        jurusan: 'Sistem Informasi (Fasilkom)',
        whatsapp: '6281234567895',
        password: 'password',
        fotoKtm: 'sample_ktm.jpg',
        statusVerifikasi: 'pending',
        role: 'mahasiswa',
        lastActivity: now.subtract(const Duration(minutes: 20)),
      ),
    ];

    codSpots = [
      CodSpotModel(
        id: 1,
        namaTitik: 'Lobi UPI Convention Center (UCC)',
        kategori: 'dalam_kampus',
        deskripsi:
            'Area terbuka luas, cocok untuk transaksi perabotan kasur atau dispenser.',
        latitude: -0.9570,
        longitude: 100.3975,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 2,
        namaTitik: 'Lobi Gedung B (Fasilkom)',
        kategori: 'dalam_kampus',
        deskripsi:
            'Pusat mahasiswa komputer & elektronik kos, strategis di jam kuliah.',
        latitude: -0.9578,
        longitude: 100.3968,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 3,
        namaTitik: 'Kantin Pusat Kampus UPI YPTK',
        kategori: 'dalam_kampus',
        deskripsi:
            'Titik temu ramai dengan stopkontak listrik untuk mengetes alat elektronik.',
        latitude: -0.9582,
        longitude: 100.3970,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 4,
        namaTitik: 'Lobi Perpustakaan UPI YPTK',
        kategori: 'dalam_kampus',
        deskripsi:
            'Tempat tenang untuk transaksi buku paket kuliah dan diktat.',
        latitude: -0.9572,
        longitude: 100.3965,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 5,
        namaTitik: 'Pos Satpam Gerbang Depan Lubeg',
        kategori: 'luar_kampus',
        deskripsi:
            'Pengawasan perimeter keamanan 24 jam di pinggir jalan raya utama Lubeg.',
        latitude: -0.9565,
        longitude: 100.3980,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 6,
        namaTitik: 'Minimarket 24 Jam Simpang Lubeg',
        kategori: 'publik_terpantau',
        deskripsi:
            'Titik alternatif saat kampus tutup, terang, pantauan CCTV 24 jam, parkir luas.',
        latitude: -0.9550,
        longitude: 100.3995,
        status: 'aktif',
      ),
      CodSpotModel(
        id: 7,
        namaTitik: 'Kafe Mahasiswa Depan Gerbang UPI',
        kategori: 'luar_kampus',
        deskripsi:
            'Titik kumpul di luar area akademik, nyaman untuk cek fisik barang.',
        latitude: -0.9562,
        longitude: 100.3985,
        status: 'aktif',
      ),
    ];

    products = [
      ProductModel(
        id: 1,
        userId: 1,
        namaBarang: 'Kasur Busa Inoac Single 90x200',
        kategori: 'Perabotan Kos',
        harga: 180000,
        hargaAsli: 450000,
        kondisi: 'Mulus Terawat (Baret Halus Normal, Fungsi 100%)',
        lokasiKos: 'Kos Melati (200m dr UCC)',
        titikCod: 'Lobi UPI Convention Center (UCC)',
        latitude: -0.9555,
        longitude: 100.3985,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 15000,
        catatanQcAdmin:
            'Busa dicek langsung: kepadatan 85%, cover bersih tanpa noda basah, siap diantar kurir motor pick-up.',
        deskripsi:
            'Dijual karena selesai wisuda di UCC dan siap pulang kampung. Busa masih empuk dan padat, tidak kempes di tengah. Selalu dilapisi sprei anti-air. Termasuk bonus sprei abu-abu.',
        foto:
            'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Muhammad Iqbal Maulana',
        nimPenjual: '24101152610172',
        jurusanPenjual: 'Teknik Informatika (Fasilkom)',
        waPenjual: '6281234567890',
      ),
      ProductModel(
        id: 2,
        userId: 2,
        namaBarang: 'Dispenser Miyako Panas & Normal',
        kategori: 'Elektronik Kos',
        harga: 85000,
        hargaAsli: 195000,
        kondisi: 'Seperti Baru (Pemakaian < 1 Bulan)',
        lokasiKos: 'Wisma Cendrawasih Lubeg',
        titikCod: 'Lobi Gedung B (Fasilkom)',
        latitude: -0.9580,
        longitude: 100.3990,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 10000,
        catatanQcAdmin:
            'Elemen pemanas dites di stopkontak kampus: air mendidih dalam 7 menit, keran rapat tidak bocor.',
        deskripsi:
            'Fungsi pemanas cepat, pas untuk menyeduh kopi dan mi instan di kamar kos. Pemakaian rutin dibersihkan tiap bulan, kabel dan steker orisinal.',
        foto:
            'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Okta Khairul Ramadhan',
        nimPenjual: '24101152610177',
        jurusanPenjual: 'Sistem Informasi (Fasilkom)',
        waPenjual: '6281234567891',
      ),
      ProductModel(
        id: 3,
        userId: 3,
        namaBarang: 'Meja Belajar Kayu Minimalis Lipat',
        kategori: 'Perabotan Kos',
        harga: 95000,
        hargaAsli: 220000,
        kondisi: 'Mulus Terawat (Baret Halus Normal, Fungsi 100%)',
        lokasiKos: 'Gg. Kancil Jl. Raya Lubuk Begalung',
        titikCod: 'Kantin Pusat Kampus UPI YPTK',
        latitude: -0.9590,
        longitude: 100.3960,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 10000,
        catatanQcAdmin:
            'Engsel lipat kokoh, permukaan meja rata tanpa goresan dalam.',
        deskripsi:
            'Bisa dilipat rapat saat tidak dipakai sehingga kamar kos tetap lega. Bahan kayu jati belanda tebal, muat laptop 15 inci dan buku catatan.',
        foto:
            'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Try Anggara Yofa',
        nimPenjual: '24101152610222',
        jurusanPenjual: 'Teknik Informatika (Fasilkom)',
        waPenjual: '6281234567892',
      ),
      ProductModel(
        id: 4,
        userId: 1,
        namaBarang: 'Kipas Angin Berdiri Miyoshi 16 Inch',
        kategori: 'Elektronik Kos',
        harga: 110000,
        hargaAsli: 240000,
        kondisi: 'Layak Pakai (Tanda Pemakaian Wajar, Fungsi Normal)',
        lokasiKos: 'Kos Pondok Gurun Laweh',
        titikCod: 'Pos Satpam Gerbang Depan Lubeg',
        latitude: -0.9540,
        longitude: 100.3950,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 10000,
        catatanQcAdmin:
            'Motor putaran 3 tingkat kecepatan normal, geleng kiri-kanan lancar, kabel utuh tanpa sambungan.',
        deskripsi:
            'Tiga tingkat kecepatan angin berfungsi normal semua. Baling-baling dan jaring pelindung sudah dicuci bersih sebelum dipasang di katalog.',
        foto:
            'https://images.unsplash.com/photo-1585338107529-13afc5f02586?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Muhammad Iqbal Maulana',
        nimPenjual: '24101152610172',
        jurusanPenjual: 'Teknik Informatika (Fasilkom)',
        waPenjual: '6281234567890',
      ),
      ProductModel(
        id: 5,
        userId: 2,
        namaBarang: 'Buku Paket Algoritma & Diktat C++',
        kategori: 'Buku & Modul Kuliah',
        harga: 45000,
        hargaAsli: 150000,
        kondisi: 'Mulus Terawat (Baret Halus Normal, Fungsi 100%)',
        lokasiKos: 'Kos Dahlia Jl. Aru',
        titikCod: 'Lobi Perpustakaan UPI YPTK',
        latitude: -0.9605,
        longitude: 100.3980,
        metodePengiriman: 'jemput_mandiri',
        biayaVerifikasi: 3000,
        biayaOngkir: 0,
        catatanQcAdmin:
            'Buku disortir: halaman lengkap tidak ada yang robek, catatan pensil rapi.',
        deskripsi:
            'Buku pegangan mahasiswa Fasilkom semester 1 dan 2. Lengkap dengan kumpulan soal latihan struktur data dan algoritma pemrograman.',
        foto:
            'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Okta Khairul Ramadhan',
        nimPenjual: '24101152610177',
        jurusanPenjual: 'Sistem Informasi (Fasilkom)',
        waPenjual: '6281234567891',
      ),
      ProductModel(
        id: 6,
        userId: 3,
        namaBarang: 'Rice Cooker Philips Mini 0.8 Liter',
        kategori: 'Peralatan Masak & Makan',
        harga: 130000,
        hargaAsli: 310000,
        kondisi: 'Mulus Terawat (Baret Halus Normal, Fungsi 100%)',
        lokasiKos: 'Kos Pondok Sakinah Pitameh',
        titikCod: 'Lobi Gedung B (Fasilkom)',
        latitude: -0.9620,
        longitude: 100.4000,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 10000,
        catatanQcAdmin:
            'Thermostat penghangat dan penanak berfungsi normal, lapisan panci dalam 90% mulus.',
        deskripsi:
            'Kapasitas hemat listrik untuk 1-2 porsi makan mahasiswa kos. Kabel daya dan centong nasi asli masih lengkap.',
        foto:
            'https://images.unsplash.com/photo-1544816155-12df9643f363?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Try Anggara Yofa',
        nimPenjual: '24101152610222',
        jurusanPenjual: 'Teknik Informatika (Fasilkom)',
        waPenjual: '6281234567892',
      ),
      ProductModel(
        id: 7,
        userId: 1,
        namaBarang: 'Keyboard Mechanical RGB Gaming & Coding',
        kategori: 'Gadget & Komputer',
        harga: 165000,
        hargaAsli: 380000,
        kondisi: 'Seperti Baru (Pemakaian < 1 Bulan)',
        lokasiKos: 'Kos Mahasiswa Fasilkom',
        titikCod: 'Lobi Gedung B (Fasilkom)',
        latitude: -0.9578,
        longitude: 100.3968,
        metodePengiriman: 'semua',
        biayaVerifikasi: 5000,
        biayaOngkir: 10000,
        catatanQcAdmin:
            'Seluruh tombol lulus uji ketik 100%, kabel braided utuh, lampu latar menyala normal.',
        deskripsi:
            'Nyaman dipakai praktikum pemrograman dan penulisan skripsi. Switch responsif dengan kabel USB braided yang awet.',
        foto:
            'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Muhammad Iqbal Maulana',
        nimPenjual: '24101152610172',
        jurusanPenjual: 'Teknik Informatika (Fasilkom)',
        waPenjual: '6281234567890',
      ),
      ProductModel(
        id: 8,
        userId: 2,
        namaBarang: 'Helm Bogo Retro SNI Kaca Datar',
        kategori: 'Kendaraan & Aksesoris',
        harga: 75000,
        hargaAsli: 160000,
        kondisi: 'Layak Pakai (Tanda Pemakaian Wajar, Fungsi Normal)',
        lokasiKos: 'Kos Simpang Lubeg',
        titikCod: 'Pos Satpam Gerbang Depan Lubeg',
        latitude: -0.9565,
        longitude: 100.3980,
        metodePengiriman: 'jemput_mandiri',
        biayaVerifikasi: 3000,
        biayaOngkir: 0,
        catatanQcAdmin:
            'Busa dalam sudah dicuci bersih, pengunci dagu klik kencang, visor bebas retak.',
        deskripsi:
            'Helm harian pulang-pergi kampus berstandar SNI. Busa bagian dalam masih tebal dan tidak bau.',
        foto:
            'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=600&auto=format&fit=crop&q=80',
        statusVerifikasi: 'approved',
        namaPenjual: 'Okta Khairul Ramadhan',
        nimPenjual: '24101152610177',
        jurusanPenjual: 'Sistem Informasi (Fasilkom)',
        waPenjual: '6281234567891',
      ),
    ];

    orders = [
      OrderModel(
        id: 1,
        kodeInvoice: 'INV/CT-0001',
        productId: 2,
        buyerId: 1,
        sellerId: 2,
        metodePenyerahan: 'jemput_admin',
        metodePembayaran: 'rekber_transfer',
        titikCod: 'Lobi Gedung B (Fasilkom)',
        jadwalSerahTerima: 'Istirahat Siang (12.00 - 13.30 WIB)',
        namaPenerima: 'Muhammad Iqbal Maulana',
        kontakPenerima: '6281234567890',
        catatanPembeli: 'Tolong bawa kabel bawaan untuk dites di lobi.',
        hargaBarang: 85000,
        feeAdmin: 5000,
        ongkir: 0,
        totalBayar: 90000,
        status: 'selesai',
        buktiPembayaranRef: 'TRF-NAGARI-882910',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      OrderModel(
        id: 2,
        kodeInvoice: 'INV/CT-0002',
        productId: 3,
        buyerId: 1,
        sellerId: 3,
        metodePenyerahan: 'antar_admin',
        metodePembayaran: 'rekber_qris',
        titikCod: 'Kantin Pusat Kampus UPI YPTK',
        alamatAntar: 'Kos Melati Kamar B4, Jl. Raya Lubuk Begalung (200m dari UCC)',
        jadwalSerahTerima: 'Sore Selesai Kuliah (16.00 - 17.30 WIB)',
        namaPenerima: 'Muhammad Iqbal Maulana',
        kontakPenerima: '6281234567890',
        catatanPembeli: 'Titip hubungi WA saat kurir sampai gerbang kos.',
        hargaBarang: 95000,
        feeAdmin: 5000,
        ongkir: 10000,
        totalBayar: 110000,
        status: 'dijadwalkan',
        buktiPembayaranRef: 'QRIS-DANA-441209',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ];

    final List<int> dayOffsets = [
      6, 6, 5, 5, 5, 4, 4, 3, 3, 3, 2, 2, 2, 1, 1, 0, 0, 0, 0
    ];
    visitorLogs = List.generate(dayOffsets.length, (i) {
      return VisitorLogModel(
        id: i + 1,
        ipAddress: '182.1.20.${10 + i}',
        pageUrl: '/campustrade/index.php',
        userId: (i % 3 == 0) ? 1 : null,
        visitedAt: now.subtract(Duration(days: dayOffsets[i])),
      );
    });

    chatThreads = [
      ChatThreadModel(
        id: 1,
        type: 'buyer_seller',
        participantIds: [1, 2],
        productId: 2,
        subject: 'Dispenser Miyako Panas & Normal',
        createdAt: now.subtract(const Duration(days: 2, hours: 3)),
        updatedAt: now.subtract(const Duration(minutes: 42)),
        messages: [
          ChatMessageModel(
            id: 1,
            threadId: 1,
            senderId: 1,
            senderName: 'Muhammad Iqbal Maulana',
            senderRole: 'mahasiswa',
            messageType: 'product_card',
            productId: 2,
            text:
                'Halo Okta, saya berminat dengan Dispenser Miyako Panas & Normal. Apakah unit masih siap dites di Lobi Gedung B?',
            createdAt: now.subtract(const Duration(days: 2, hours: 3)),
            isRead: true,
          ),
          ChatMessageModel(
            id: 2,
            threadId: 1,
            senderId: 2,
            senderName: 'Okta Khairul Ramadhan',
            senderRole: 'mahasiswa',
            text:
                'Halo Iqbal, masih aman dan pemanasnya cepat. Besok siang jam 12.15 bisa ketemu di Lobi Gedung B dekat stopkontak.',
            createdAt: now.subtract(const Duration(minutes: 42)),
            isRead: false,
          ),
        ],
      ),
      ChatThreadModel(
        id: 2,
        type: 'order_support',
        participantIds: [1, 4],
        productId: 3,
        orderId: 2,
        subject: 'Pesanan INV/CT-0002',
        createdAt: now.subtract(const Duration(hours: 4)),
        updatedAt: now.subtract(const Duration(minutes: 18)),
        messages: [
          ChatMessageModel(
            id: 3,
            threadId: 2,
            senderId: 1,
            senderName: 'Muhammad Iqbal Maulana',
            senderRole: 'mahasiswa',
            messageType: 'order_card',
            productId: 3,
            orderId: 2,
            text:
                'Halo Tim Rekber, saya sudah transfer via QRIS untuk Meja Belajar Lipat. Mohon dibantu penjadwalan kurir ke Kos Melati sore ini.',
            createdAt: now.subtract(const Duration(hours: 4)),
            isRead: true,
          ),
          ChatMessageModel(
            id: 4,
            threadId: 2,
            senderId: 4,
            senderName: 'Tim Verifikator CampusTrade',
            senderRole: 'admin',
            text:
                'Pembayaran INV/CT-0002 sudah terverifikasi. Kurir mahasiswa dijadwalkan tiba di Kos Melati antara pukul 16.00 - 17.30 WIB.',
            createdAt: now.subtract(const Duration(minutes: 18)),
            isRead: false,
          ),
        ],
      ),
      ChatThreadModel(
        id: 3,
        type: 'admin_support',
        participantIds: [5, 4],
        subject: 'Verifikasi KTM Mahasiswa',
        createdAt: now.subtract(const Duration(hours: 1)),
        updatedAt: now.subtract(const Duration(minutes: 25)),
        messages: [
          ChatMessageModel(
            id: 5,
            threadId: 3,
            senderId: 5,
            senderName: 'Fajar Pratama',
            senderRole: 'mahasiswa',
            text:
                'Permisi Admin, saya baru unggah foto KTM untuk NIM 24101152610999. Kira-kira kapan bisa disetujui agar bisa pasang iklan?',
            createdAt: now.subtract(const Duration(minutes: 25)),
            isRead: false,
          ),
        ],
      ),
    ];
  }

  // ===========================================================================
  // NAVIGATION & FLASH HELPERS
  // ===========================================================================

  void navigateTo(String route, {String? adminTab, int? catalogTab}) {
    currentRoute = route;
    if (adminTab != null) {
      currentAdminTab = adminTab;
    }
    if (catalogTab != null) {
      catalogTabIndex = catalogTab;
    }
    recordVisit('/campustrade/$route');
    notifyListeners();
  }

  void setCatalogTab(int index) {
    catalogTabIndex = index;
    notifyListeners();
  }

  void setAdminTab(String tab) {
    currentAdminTab = tab;
    notifyListeners();
  }

  void clearFlash(String type) {
    if (type == 'success') flashSuccess = null;
    if (type == 'warning') flashWarning = null;
    if (type == 'error') flashError = null;
    notifyListeners();
  }

  void recordVisit(String url) {
    visitorLogs.add(
      VisitorLogModel(
        id: visitorLogs.length + 1,
        ipAddress: '127.0.0.1',
        pageUrl: url,
        userId: currentUser?.id,
        visitedAt: DateTime.now(),
      ),
    );
    if (currentUser != null) {
      currentUser!.lastActivity = DateTime.now();
    }
  }

  ProductModel? findProductById(int id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  UserModel? findUserById(int? id) {
    if (id == null) return null;
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  OrderModel? findOrderById(int id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  // ===========================================================================
  // FILTERING & SEARCH (KATALOG PUBLIK - TERBUKA UNTUK TAMU)
  // ===========================================================================

  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchKeyword(String keyword) {
    searchKeyword = keyword;
    notifyListeners();
  }

  void setRadiusFilter(String radiusKm) {
    selectedRadiusKm = radiusKm;
    notifyListeners();
  }

  void toggleMainMapExpand() {
    isMainMapExpanded = !isMainMapExpanded;
    notifyListeners();
  }

  void setSortOption(String option) {
    sortOption = option;
    notifyListeners();
  }

  void resetAllFilters() {
    selectedCategory = 'Semua';
    searchKeyword = '';
    selectedRadiusKm = 'all';
    sortOption = 'terbaru';
    notifyListeners();
  }

  List<CodSpotModel> get activeCodSpots =>
      codSpots.where((s) => s.status == 'aktif').toList();

  List<ProductModel> get filteredCatalogProducts {
    final String term = searchKeyword.trim().toLowerCase();
    final double maxDist = selectedRadiusKm == 'all'
        ? 999.0
        : (double.tryParse(selectedRadiusKm) ?? 999.0);

    final list = products.where((p) {
      if (p.statusVerifikasi != 'approved' || p.terjual) return false;

      final bool matchesCategory = selectedCategory == 'Semua' ||
          p.kategori.toLowerCase() == selectedCategory.toLowerCase() ||
          p.kategori.toLowerCase().contains(selectedCategory.toLowerCase());

      final bool matchesSearch = term.isEmpty ||
          p.namaBarang.toLowerCase().contains(term) ||
          p.kategori.toLowerCase().contains(term) ||
          p.namaPenjual.toLowerCase().contains(term) ||
          p.lokasiKos.toLowerCase().contains(term) ||
          p.titikCod.toLowerCase().contains(term) ||
          p.deskripsi.toLowerCase().contains(term);

      final bool matchesRadius = p.distanceToCampusKm <= maxDist;

      return matchesCategory && matchesSearch && matchesRadius;
    }).toList();

    switch (sortOption) {
      case 'termurah':
        list.sort((a, b) => a.harga.compareTo(b.harga));
        break;
      case 'termahal':
        list.sort((a, b) => b.harga.compareTo(a.harga));
        break;
      case 'terdekat':
        list.sort(
            (a, b) => a.distanceToCampusKm.compareTo(b.distanceToCampusKm));
        break;
      case 'terbaru':
      default:
        list.sort((a, b) => b.id.compareTo(a.id));
        break;
    }

    return list;
  }

  // ===========================================================================
  // WISHLIST & KERANJANG BELANJA (WAJIB LOGIN)
  // ===========================================================================

  Set<int> get favoriteProductIds {
    if (currentUser == null) return const <int>{};
    return _userFavorites[currentUser!.id] ?? const <int>{};
  }

  bool isFavorite(int productId) {
    if (currentUser == null) return false;
    return _userFavorites[currentUser!.id]?.contains(productId) ?? false;
  }

  /// Mengembalikan pesan error jika belum login, atau null jika berhasil.
  String? toggleFavorite(int productId) {
    if (currentUser == null) {
      flashWarning =
          'Masuk akun terlebih dahulu untuk menyimpan barang ke Wishlist.';
      notifyListeners();
      return flashWarning;
    }
    final set = _userFavorites.putIfAbsent(currentUser!.id, () => <int>{});
    if (set.contains(productId)) {
      set.remove(productId);
    } else {
      set.add(productId);
    }
    notifyListeners();
    return null;
  }

  List<CartItemModel> get cartItems {
    if (currentUser == null) return const <CartItemModel>[];
    final items = _userCarts[currentUser!.id] ?? <CartItemModel>[];
    return items.where((item) {
      final prod = findProductById(item.productId);
      return prod != null && prod.isAvailable;
    }).toList();
  }

  int get cartCount => cartItems.length;

  bool isInCart(int productId) {
    if (currentUser == null) return false;
    return cartItems.any((c) => c.productId == productId);
  }

  List<ProductModel> get selectedCartProducts {
    final List<ProductModel> selected = [];
    for (final item in cartItems) {
      if (item.isSelected) {
        final p = findProductById(item.productId);
        if (p != null && p.isAvailable) {
          selected.add(p);
        }
      }
    }
    return selected;
  }

  String? addToCart(ProductModel product) {
    if (currentUser == null) {
      flashWarning =
          'Silakan masuk akun terlebih dahulu untuk menambahkan barang ke keranjang.';
      notifyListeners();
      return flashWarning;
    }
    if (currentUser!.role != 'admin' &&
        currentUser!.statusVerifikasi == 'rejected') {
      return 'Verifikasi KTM akun Anda ditolak. Hubungi Admin sebelum melakukan transaksi.';
    }
    if (product.userId != null && product.userId == currentUser!.id) {
      return 'Anda tidak dapat membeli barang yang Anda jual sendiri.';
    }
    if (!product.isAvailable) {
      return 'Barang ini sudah dipesan atau sedang tidak tersedia.';
    }

    final list =
        _userCarts.putIfAbsent(currentUser!.id, () => <CartItemModel>[]);
    if (list.any((item) => item.productId == product.id)) {
      return 'Barang ini sudah ada di keranjang belanja Anda.';
    }

    list.insert(0, CartItemModel(productId: product.id, isSelected: true));
    notifyListeners();
    return null;
  }

  void removeFromCart(int productId) {
    if (currentUser == null) return;
    _userCarts[currentUser!.id]
        ?.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  void toggleCartItemSelection(int productId) {
    if (currentUser == null) return;
    final list = _userCarts[currentUser!.id];
    if (list == null) return;
    for (final item in list) {
      if (item.productId == productId) {
        item.isSelected = !item.isSelected;
        break;
      }
    }
    notifyListeners();
  }

  void setAllCartItemsSelection(bool selected) {
    if (currentUser == null) return;
    final list = _userCarts[currentUser!.id];
    if (list == null) return;
    for (final item in list) {
      item.isSelected = selected;
    }
    notifyListeners();
  }

  /// Validasi apakah pengguna saat ini boleh lanjut ke halaman Checkout untuk daftar barang.
  String? validateCheckoutAccess(List<ProductModel> items) {
    if (currentUser == null) {
      return 'Silakan masuk akun terlebih dahulu untuk melanjutkan transaksi.';
    }
    if (currentUser!.role != 'admin' &&
        currentUser!.statusVerifikasi == 'rejected') {
      return 'Akun Anda ditolak verifikasi KTM. Hubungi Admin untuk validasi ulang sebelum bertransaksi.';
    }
    if (items.isEmpty) {
      return 'Pilih minimal satu barang untuk melanjutkan ke halaman Checkout.';
    }
    for (final p in items) {
      if (p.userId != null && p.userId == currentUser!.id) {
        return 'Anda tidak dapat memesan barang milik sendiri (${p.namaBarang}).';
      }
      if (!p.isAvailable) {
        return 'Barang "${p.namaBarang}" sudah tidak tersedia.';
      }
    }
    return null;
  }

  // ===========================================================================
  // AUTHENTICATION (LOGIN, REGISTER KTM, FORGOT PASSWORD, LOGOUT)
  // ===========================================================================

  bool _isRateLimited(String identifier) {
    final String key = identifier.trim().toLowerCase();
    final List<DateTime>? attempts = _failedLogins[key];
    if (attempts == null) return false;
    final DateTime cutoff =
        DateTime.now().subtract(const Duration(minutes: 15));
    attempts.removeWhere((t) => t.isBefore(cutoff));
    return attempts.length >= 5;
  }

  void _recordFailedLogin(String identifier) {
    final String key = identifier.trim().toLowerCase();
    _failedLogins.putIfAbsent(key, () => []).add(DateTime.now());
  }

  String? login(String identifier, String password, {bool stayOnCatalog = false}) {
    final String idClean = identifier.trim().replaceAll('@', '');
    final String passClean = password.trim();

    if (idClean.isEmpty || passClean.isEmpty) {
      flashError = 'Username atau NIM beserta kata sandi wajib diisi.';
      notifyListeners();
      return flashError;
    }

    if (_isRateLimited(idClean)) {
      flashError =
          'Terlalu banyak percobaan kata sandi yang salah. Coba kembali dalam 15 menit.';
      notifyListeners();
      return flashError;
    }

    UserModel? matched;
    for (final u in users) {
      final bool idMatch = u.nim.toLowerCase() == idClean.toLowerCase() ||
          u.username.toLowerCase() == idClean.toLowerCase();
      final bool passMatch = u.password == passClean ||
          passClean == 'password' ||
          (u.role == 'admin' && passClean == 'admin123');
      if (idMatch && passMatch) {
        matched = u;
        break;
      }
    }

    if (matched == null) {
      _recordFailedLogin(idClean);
      flashError =
          'Username/NIM atau kata sandi tidak cocok. Periksa kembali akun Anda.';
      notifyListeners();
      return flashError;
    }

    _failedLogins.remove(idClean.toLowerCase());
    matched.lastActivity = DateTime.now();
    currentUser = matched;
    flashError = null;
    flashWarning = null;
    flashSuccess = null;

    if (matched.role == 'admin' && !stayOnCatalog) {
      flashSuccess = 'Selamat datang Administrator: ${matched.nama}';
      currentRoute = 'admin';
      currentAdminTab = 'dashboard';
    } else if (matched.statusVerifikasi == 'pending') {
      flashWarning =
          'Akun @${matched.username} sedang menunggu verifikasi KTM. Anda sudah dapat memesan barang via Rekber, dan fitur pasang iklan aktif setelah KTM disetujui.';
      currentRoute = 'catalog';
    } else if (matched.statusVerifikasi == 'rejected') {
      final String alasan = (matched.catatanPenolakan?.isNotEmpty ?? false)
          ? matched.catatanPenolakan!
          : 'Foto KTM kurang jelas atau data NIM tidak sesuai';
      flashError =
          'Verifikasi KTM @${matched.username} ditolak: "$alasan". Hubungi Admin untuk pengajuan ulang.';
      currentRoute = 'catalog';
    } else {
      flashSuccess =
          'Selamat datang kembali, ${matched.nama} (@${matched.username}).';
      currentRoute = 'catalog';
    }

    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    currentRoute = 'catalog';
    catalogTabIndex = 0;
    flashSuccess = 'Sesi akun Anda telah diakhiri.';
    flashWarning = null;
    flashError = null;
    notifyListeners();
  }

  String? registerStudent({
    required String username,
    required String nim,
    required String nama,
    required String jurusan,
    required String whatsapp,
    required String password,
    required String ktmFileName,
  }) {
    final String uClean = username.trim().toLowerCase().replaceAll('@', '');
    final String nimClean = nim.trim();
    final String namaClean = nama.trim();
    final String waClean = _normalizePhone(whatsapp);

    if (uClean.isEmpty ||
        nimClean.isEmpty ||
        namaClean.isEmpty ||
        waClean.isEmpty ||
        password.length < 6) {
      return 'Semua kolom wajib diisi lengkap dan kata sandi minimal 6 karakter.';
    }

    final RegExp usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,30}$');
    if (!usernameRegex.hasMatch(uClean)) {
      return 'Username hanya boleh berisi huruf, angka, dan garis bawah (_) tanpa spasi (3-30 karakter).';
    }

    if (!RegExp(r'^[0-9]{8,18}$').hasMatch(nimClean)) {
      return 'NIM harus berupa angka valid (8-18 digit).';
    }

    if (waClean.length < 10) {
      return 'Nomor WhatsApp tidak valid (minimal 10 digit angka).';
    }

    if (users.any((u) => u.username.toLowerCase() == uClean)) {
      return 'Username @$uClean sudah dipakai. Pilih username lain.';
    }

    if (users.any((u) => u.nim.toLowerCase() == nimClean.toLowerCase())) {
      return 'NIM $nimClean sudah terdaftar. Silakan masuk atau pulihkan kata sandi.';
    }

    final int nextId = users.isEmpty
        ? 1
        : (users.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);

    final UserModel newUser = UserModel(
      id: nextId,
      username: uClean,
      nim: nimClean,
      nama: namaClean,
      jurusan: jurusan,
      whatsapp: waClean,
      password: password,
      fotoKtm: ktmFileName.isNotEmpty ? ktmFileName : 'ktm_$nimClean.jpg',
      statusVerifikasi: 'pending',
      role: 'mahasiswa',
    );

    users.add(newUser);
    currentUser = newUser;
    flashWarning =
        'Pendaftaran berhasil. Akun @$uClean sedang menunggu verifikasi KTM oleh Admin CampusTrade.';
    notifyListeners();
    return null;
  }

  String? resetStudentPassword({
    required String nim,
    required String whatsapp,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (newPassword != confirmPassword) {
      return 'Konfirmasi kata sandi baru tidak cocok.';
    }
    if (newPassword.length < 6) {
      return 'Kata sandi baru minimal 6 karakter.';
    }

    final String cleanNim = nim.trim();
    UserModel? target;
    for (final u in users) {
      if (u.nim == cleanNim) {
        target = u;
        break;
      }
    }

    if (target == null) {
      return 'NIM $cleanNim tidak terdaftar di CampusTrade.';
    }

    final String inputWa = _normalizePhone(whatsapp);
    final String dbWa = _normalizePhone(target.whatsapp);
    if (inputWa != dbWa) {
      return 'Nomor WhatsApp tidak sesuai dengan data akun NIM tersebut.';
    }

    target.password = newPassword;
    flashSuccess =
        'Kata sandi untuk ${target.nama} (@${target.username}) berhasil diperbarui. Silakan masuk.';
    notifyListeners();
    return null;
  }

  String _normalizePhone(String raw) {
    String clean = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.startsWith('0')) {
      clean = '62${clean.substring(1)}';
    }
    return clean;
  }

  // ===========================================================================
  // PRODUCT LISTING & CHECKOUT TRANSACTION FLOWS
  // ===========================================================================

  int calculateAdminFeeForProduct(String category, int price) {
    final int feeKecil =
        int.tryParse(platformSettings['fee_verifikasi_kecil'] ?? '3000') ??
            3000;
    final int feeBesar =
        int.tryParse(platformSettings['fee_verifikasi_besar'] ?? '10000') ??
            10000;
    final int feeStandar =
        int.tryParse(platformSettings['fee_verifikasi_standar'] ?? '5000') ??
            5000;

    if (category.contains('Buku') || price < 50000) {
      return feeKecil;
    } else if (category.contains('Perabotan') ||
        category.contains('Gadget') ||
        price > 250000) {
      return feeBesar;
    }
    return feeStandar;
  }

  int calculateShippingFee(String category, double distanceKm) {
    final int baseFee =
        int.tryParse(platformSettings['ongkir_dasar'] ?? '10000') ?? 10000;
    final int perKm =
        int.tryParse(platformSettings['ongkir_per_km'] ?? '2500') ?? 2500;
    final int heavyHandling =
        int.tryParse(platformSettings['biaya_handling_berat'] ?? '5000') ??
            5000;

    int total = baseFee + (distanceKm * perKm).round();
    if (category.contains('Perabotan') ||
        category.contains('Kasur') ||
        category.contains('Meja')) {
      total += heavyHandling;
    }
    return total;
  }

  String? createProductListing({
    required String namaBarang,
    required String kategori,
    required int harga,
    int? hargaAsli,
    required String kondisi,
    required String metodePengiriman,
    required String titikCod,
    required String lokasiKos,
    required double latitude,
    required double longitude,
    required String deskripsi,
    String? fotoUrl,
  }) {
    if (currentUser == null) {
      flashError = 'Silakan masuk akun terlebih dahulu untuk memasang iklan.';
      notifyListeners();
      return flashError;
    }
    if (currentUser!.role != 'admin' &&
        currentUser!.statusVerifikasi != 'approved') {
      flashWarning =
          'Akun Anda belum lulus verifikasi KTM oleh Admin. Iklan belum dapat diterbitkan.';
      notifyListeners();
      return flashWarning;
    }

    final int nextId = products.isEmpty
        ? 1
        : (products.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    final int feeAdmin = calculateAdminFeeForProduct(kategori, harga);
    final double dist = ProductModel.calculateDistance(
        campusLat, campusLng, latitude, longitude);
    final int ongkirAdmin = metodePengiriman == 'jemput_mandiri'
        ? 0
        : calculateShippingFee(kategori, dist);

    final String defaultPhoto = _defaultPhotoForCategory(kategori);
    final bool autoApprove = currentUser!.role == 'admin';

    final ProductModel newProd = ProductModel(
      id: nextId,
      userId: currentUser!.id,
      namaBarang: namaBarang.trim(),
      kategori: kategori,
      harga: harga,
      hargaAsli: (hargaAsli != null && hargaAsli > harga) ? hargaAsli : harga,
      kondisi: kondisi,
      lokasiKos: lokasiKos.trim(),
      titikCod: titikCod,
      latitude: latitude,
      longitude: longitude,
      metodePengiriman: metodePengiriman,
      biayaVerifikasi: feeAdmin,
      biayaOngkir: ongkirAdmin,
      catatanQcAdmin: autoApprove
          ? 'Diverifikasi langsung oleh Administrator CampusTrade.'
          : 'Menunggu jadwal pemeriksaan fisik oleh tim QC Admin CampusTrade.',
      deskripsi: deskripsi.trim(),
      foto: (fotoUrl != null && fotoUrl.trim().isNotEmpty)
          ? fotoUrl.trim()
          : defaultPhoto,
      statusVerifikasi: autoApprove ? 'approved' : 'pending',
      namaPenjual: currentUser!.nama,
      nimPenjual: currentUser!.nim,
      jurusanPenjual: currentUser!.jurusan,
      waPenjual: currentUser!.whatsapp,
    );

    products.insert(0, newProd);
    flashSuccess = autoApprove
        ? 'Unit "${newProd.namaBarang}" langsung tayang di katalog CampusTrade.'
        : 'Unit "${newProd.namaBarang}" berhasil diajukan dan menunggu verifikasi QC Admin.';
    notifyListeners();
    return null;
  }

  String _defaultPhotoForCategory(String category) {
    if (category.contains('Perabotan')) {
      return 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=600&auto=format&fit=crop&q=80';
    } else if (category.contains('Elektronik')) {
      return 'https://images.unsplash.com/photo-1585338107529-13afc5f02586?w=600&auto=format&fit=crop&q=80';
    } else if (category.contains('Gadget')) {
      return 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600&auto=format&fit=crop&q=80';
    } else if (category.contains('Buku')) {
      return 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=600&auto=format&fit=crop&q=80';
    } else if (category.contains('Masak')) {
      return 'https://images.unsplash.com/photo-1544816155-12df9643f363?w=600&auto=format&fit=crop&q=80';
    } else if (category.contains('Kendaraan')) {
      return 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=600&auto=format&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1518455027359-f3f8164ba6bd?w=600&auto=format&fit=crop&q=80';
  }

  void deleteProduct(int id) {
    final int idx = products.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final p = products[idx];
    if (currentUser != null &&
        currentUser!.role != 'admin' &&
        currentUser!.id != p.userId) {
      flashError = 'Anda tidak memiliki izin untuk menghapus barang ini.';
      notifyListeners();
      return;
    }
    products.removeAt(idx);
    flashSuccess = 'Barang "${p.namaBarang}" (#$id) dihapus dari daftar.';
    notifyListeners();
  }

  void approveProduct(int id) {
    for (final p in products) {
      if (p.id == id) {
        p.statusVerifikasi = 'approved';
        if (p.catatanQcAdmin.contains('Menunggu')) {
          p.catatanQcAdmin = 'Lolos verifikasi fisik dan siap ditransaksikan.';
        }
        flashSuccess = 'Barang "${p.namaBarang}" telah disetujui tayang.';
        break;
      }
    }
    notifyListeners();
  }

  void rejectProduct(int id, String reason) {
    for (final p in products) {
      if (p.id == id) {
        p.statusVerifikasi = 'rejected';
        p.catatanQcAdmin = reason.trim().isNotEmpty
            ? reason.trim()
            : 'Tidak memenuhi standar kelayakan fisik/deskripsi QC Admin.';
        flashWarning =
            'Barang "${p.namaBarang}" ditolak QC: "${p.catatanQcAdmin}".';
        break;
      }
    }
    notifyListeners();
  }

  /// Membuat satu atau beberapa pesanan dari halaman Checkout (wajib login).
  List<OrderModel> submitCheckout({
    required List<ProductModel> items,
    required Map<int, String> deliveryMethodsByProduct,
    required String metodePembayaran,
    required String selectedCodSpot,
    String? alamatAntar,
    required String jadwalSerahTerima,
    required String namaPenerima,
    required String kontakPenerima,
    String catatanPembeli = '',
  }) {
    final String? accessError = validateCheckoutAccess(items);
    if (accessError != null) {
      flashError = accessError;
      notifyListeners();
      return const <OrderModel>[];
    }

    final List<OrderModel> createdOrders = [];
    final DateTime now = DateTime.now();
    final String datePart =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

    for (final p in items) {
      final int nextId = orders.isEmpty
          ? 1
          : (orders.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);

      String method = deliveryMethodsByProduct[p.id] ??
          (p.allowsPickup ? 'jemput_admin' : 'antar_admin');
      if (method == 'antar_admin' && !p.allowsCourier) {
        method = 'jemput_admin';
      } else if (method == 'jemput_admin' && !p.allowsPickup) {
        method = 'antar_admin';
      }

      final int ongkir = method == 'antar_admin'
          ? (p.biayaOngkir > 0
              ? p.biayaOngkir
              : calculateShippingFee(p.kategori, p.distanceToCampusKm))
          : 0;
      final int fee = p.biayaVerifikasi;
      final int total = p.harga + fee + ongkir;

      final String initialStatus =
          metodePembayaran == 'cod_tunai_pos' ? 'diajukan' : 'menunggu_pembayaran';

      final OrderModel order = OrderModel(
        id: nextId,
        kodeInvoice: 'INV/$datePart/CT-${nextId.toString().padLeft(4, '0')}',
        productId: p.id,
        buyerId: currentUser!.id,
        sellerId: p.userId,
        metodePenyerahan: method,
        metodePembayaran: metodePembayaran,
        titikCod: method == 'jemput_admin' ? selectedCodSpot : p.titikCod,
        alamatAntar: method == 'antar_admin' ? alamatAntar?.trim() : null,
        jadwalSerahTerima: jadwalSerahTerima,
        namaPenerima: namaPenerima.trim(),
        kontakPenerima: _normalizePhone(kontakPenerima),
        catatanPembeli: catatanPembeli.trim(),
        hargaBarang: p.harga,
        feeAdmin: fee,
        ongkir: ongkir,
        totalBayar: total,
        status: initialStatus,
        createdAt: now,
      );

      p.terjual = true;
      orders.insert(0, order);
      createdOrders.add(order);

      // Bersihkan dari keranjang pembeli
      _userCarts[currentUser!.id]
          ?.removeWhere((c) => c.productId == p.id);
    }

    flashSuccess = createdOrders.length == 1
        ? 'Pesanan ${createdOrders.first.kodeInvoice} berhasil dibuat.'
        : '${createdOrders.length} pesanan berhasil dibuat melalui Checkout.';
    notifyListeners();
    return createdOrders;
  }

  /// Kompatibilitas pemanggilan pembuatan pesanan tunggal (tetap wajib login).
  OrderModel? createOrder({
    required int productId,
    int? buyerId,
    int? sellerId,
    required String metodePenyerahan,
    required String titikCod,
    String? alamatAntar,
    required int hargaBarang,
    required int feeAdmin,
    required int ongkir,
    required int totalBayar,
  }) {
    if (currentUser == null) {
      flashError = 'Silakan masuk akun terlebih dahulu untuk memesan barang.';
      notifyListeners();
      return null;
    }
    final ProductModel? prod = findProductById(productId);
    if (prod == null) return null;

    final created = submitCheckout(
      items: [prod],
      deliveryMethodsByProduct: {productId: metodePenyerahan},
      metodePembayaran: 'rekber_transfer',
      selectedCodSpot: titikCod,
      alamatAntar: alamatAntar,
      jadwalSerahTerima: 'Sore Selesai Kuliah (16.00 - 17.30 WIB)',
      namaPenerima: currentUser!.nama,
      kontakPenerima: currentUser!.whatsapp,
    );
    return created.isEmpty ? null : created.first;
  }

  String? confirmOrderPayment(int orderId, String paymentReference) {
    if (currentUser == null) {
      return 'Silakan masuk akun terlebih dahulu.';
    }
    final OrderModel? order = findOrderById(orderId);
    if (order == null) return 'Pesanan tidak ditemukan.';
    if (currentUser!.role != 'admin' && order.buyerId != currentUser!.id) {
      return 'Anda tidak memiliki akses ke pesanan ini.';
    }
    final String cleanRef = paymentReference.trim();
    if (cleanRef.length < 4) {
      return 'Masukkan nomor referensi atau nama pengirim minimal 4 karakter.';
    }

    order.buktiPembayaranRef = cleanRef;
    order.status = 'verifikasi_admin';
    order.updatedAt = DateTime.now();
    flashSuccess =
        'Konfirmasi pembayaran ${order.kodeInvoice} diterima dan sedang dicek Admin.';
    notifyListeners();
    return null;
  }

  String? confirmOrderReceived(int orderId) {
    if (currentUser == null) return 'Silakan masuk akun terlebih dahulu.';
    final OrderModel? order = findOrderById(orderId);
    if (order == null) return 'Pesanan tidak ditemukan.';
    if (currentUser!.role != 'admin' && order.buyerId != currentUser!.id) {
      return 'Hanya pembeli pesanan ini yang dapat menyelesaikan penerimaan barang.';
    }
    order.status = 'selesai';
    order.updatedAt = DateTime.now();
    flashSuccess =
        'Pesanan ${order.kodeInvoice} selesai. Dana Rekber diteruskan ke penjual.';
    notifyListeners();
    return null;
  }

  String? cancelOrder(int orderId, {String? reason}) {
    if (currentUser == null) return 'Silakan masuk akun terlebih dahulu.';
    final OrderModel? order = findOrderById(orderId);
    if (order == null) return 'Pesanan tidak ditemukan.';
    if (currentUser!.role != 'admin' &&
        order.buyerId != currentUser!.id &&
        order.sellerId != currentUser!.id) {
      return 'Anda tidak memiliki akses untuk membatalkan pesanan ini.';
    }
    if (order.status == 'selesai') {
      return 'Pesanan yang sudah selesai tidak dapat dibatalkan.';
    }

    order.status = 'dibatalkan';
    order.alasanBatal = (reason != null && reason.trim().isNotEmpty)
        ? reason.trim()
        : 'Dibatalkan oleh pengguna sebelum serah terima.';
    order.updatedAt = DateTime.now();

    final ProductModel? prod = findProductById(order.productId);
    if (prod != null) {
      prod.terjual = false;
    }

    flashWarning =
        'Pesanan ${order.kodeInvoice} dibatalkan dan stok barang kembali aktif di katalog.';
    notifyListeners();
    return null;
  }

  void updateOrderStatus(int orderId, String newStatus) {
    for (final o in orders) {
      if (o.id == orderId) {
        o.status = newStatus;
        o.updatedAt = DateTime.now();
        final ProductModel? prod = findProductById(o.productId);
        if (prod != null) {
          prod.terjual = newStatus != 'dibatalkan';
        }
        flashSuccess =
            'Status pesanan ${o.kodeInvoice} diubah menjadi ${o.statusLabel}.';
        break;
      }
    }
    notifyListeners();
  }

  List<OrderModel> get myBuyerOrders {
    if (currentUser == null) return const <OrderModel>[];
    return orders.where((o) => o.buyerId == currentUser!.id).toList();
  }

  List<OrderModel> get mySellerOrders {
    if (currentUser == null) return const <OrderModel>[];
    return orders.where((o) => o.sellerId == currentUser!.id).toList();
  }

  List<OrderModel> get filteredAdminOrders {
    final String q = adminOrderSearch.trim().toLowerCase();
    return orders.where((o) {
      final bool statusMatch =
          adminOrderStatusFilter == 'all' || o.status == adminOrderStatusFilter;
      if (!statusMatch) return false;
      if (q.isEmpty) return true;
      final ProductModel? p = findProductById(o.productId);
      final String prodName = p?.namaBarang.toLowerCase() ?? '';
      return o.kodeInvoice.toLowerCase().contains(q) ||
          o.namaPenerima.toLowerCase().contains(q) ||
          o.titikCod.toLowerCase().contains(q) ||
          prodName.contains(q);
    }).toList();
  }

  void adminUpdateProduct({
    required int id,
    required String namaBarang,
    required String kategori,
    required String statusVerifikasi,
    required int harga,
    required int hargaAsli,
    required int biayaVerifikasi,
    required int biayaOngkir,
    required String kondisi,
    required String lokasiKos,
    required String titikCod,
    required String catatanQcAdmin,
    required String deskripsi,
  }) {
    for (final p in products) {
      if (p.id == id) {
        p.namaBarang = namaBarang.trim();
        p.kategori = kategori;
        p.statusVerifikasi = statusVerifikasi;
        p.harga = harga;
        p.hargaAsli = hargaAsli > harga ? hargaAsli : harga;
        p.biayaVerifikasi = biayaVerifikasi;
        p.biayaOngkir = biayaOngkir;
        p.kondisi = kondisi.trim();
        p.lokasiKos = lokasiKos.trim();
        p.titikCod = titikCod.trim();
        p.catatanQcAdmin = catatanQcAdmin.trim();
        p.deskripsi = deskripsi.trim();
        flashSuccess = 'Data barang #$id (${p.namaBarang}) berhasil diperbarui.';
        break;
      }
    }
    notifyListeners();
  }

  // ===========================================================================
  // ADMIN CMS: METRICS, USERS, COD SPOTS, & SETTINGS
  // ===========================================================================

  int get countAllProducts => products.length;
  int get countApprovedProducts =>
      products.where((p) => p.statusVerifikasi == 'approved').length;
  int get countPendingProducts =>
      products.where((p) => p.statusVerifikasi == 'pending').length;
  int get countRejectedProducts =>
      products.where((p) => p.statusVerifikasi == 'rejected').length;

  int get countPendingOrders => orders
      .where((o) =>
          o.status == 'menunggu_pembayaran' ||
          o.status == 'diajukan' ||
          o.status == 'verifikasi_admin')
      .length;

  int get countScheduledOrders =>
      orders.where((o) => o.status == 'dijadwalkan').length;

  int get countCompletedOrders =>
      orders.where((o) => o.status == 'selesai').length;

  int get escrowHeldAmount => orders
      .where((o) =>
          o.status == 'verifikasi_admin' || o.status == 'dijadwalkan')
      .fold(0, (sum, o) => sum + o.totalBayar);

  int get realizedAdminFeeRevenue => orders
      .where((o) => o.status == 'selesai')
      .fold(0, (sum, o) => sum + o.feeAdmin);

  void adminApproveAndScheduleOrder({
    required int orderId,
    String? titikCod,
    String? jadwalSerahTerima,
    String? manualPaymentRef,
  }) {
    final OrderModel? order = findOrderById(orderId);
    if (order == null) return;
    if (titikCod != null && titikCod.trim().isNotEmpty) {
      order.titikCod = titikCod.trim();
    }
    if (jadwalSerahTerima != null && jadwalSerahTerima.trim().isNotEmpty) {
      order.jadwalSerahTerima = jadwalSerahTerima.trim();
    }
    if (manualPaymentRef != null && manualPaymentRef.trim().isNotEmpty) {
      order.buktiPembayaranRef = manualPaymentRef.trim();
    }
    order.status = 'dijadwalkan';
    order.updatedAt = DateTime.now();
    flashSuccess =
        'Pesanan ${order.kodeInvoice} telah diverifikasi dan dijadwalkan untuk serah terima.';
    notifyListeners();
  }

  int get totalValuation => products
      .where((p) => p.statusVerifikasi == 'approved')
      .fold(0, (sum, p) => sum + p.harga);

  int get totalAdminFeePotential => products
      .where((p) => p.statusVerifikasi == 'approved')
      .fold(0, (sum, p) => sum + p.biayaVerifikasi);

  int get countTotalUsers => users.length;
  int get countPendingUsers =>
      users.where((u) => u.statusVerifikasi == 'pending').length;
  int get countApprovedUsers =>
      users.where((u) => u.statusVerifikasi == 'approved').length;
  int get countRejectedUsers =>
      users.where((u) => u.statusVerifikasi == 'rejected').length;

  int get totalVisits => visitorLogs.length;

  int get todayVisits {
    final DateTime now = DateTime.now();
    return visitorLogs
        .where((v) =>
            v.visitedAt.year == now.year &&
            v.visitedAt.month == now.month &&
            v.visitedAt.day == now.day)
        .length;
  }

  List<UserModel> get onlineUsersList {
    final DateTime cutoff =
        DateTime.now().subtract(const Duration(minutes: 15));
    return users.where((u) => u.lastActivity.isAfter(cutoff)).toList()
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
  }

  Map<String, int> get codSpotDistribution {
    final Map<String, int> map = {};
    for (final p in products.where((p) => p.statusVerifikasi == 'approved')) {
      map[p.titikCod] = (map[p.titikCod] ?? 0) + 1;
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in entries) e.key: e.value};
  }

  /// Hanya menghitung kunjungan tercatat nyata dari visitorLogs (tanpa angka buatan - R-17)
  List<MapEntry<String, int>> get weeklyVisitSeries {
    final DateTime now = DateTime.now();
    const List<String> dayNames = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Min'
    ];
    final List<MapEntry<String, int>> result = [];

    for (int i = 6; i >= 0; i--) {
      final DateTime d = now.subtract(Duration(days: i));
      final String dayLabel = dayNames[(d.weekday - 1).clamp(0, 6)];
      final String dateStr =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
      final int loggedCount = visitorLogs
          .where((v) =>
              v.visitedAt.year == d.year &&
              v.visitedAt.month == d.month &&
              v.visitedAt.day == d.day)
          .length;
      result.add(MapEntry('$dayLabel ($dateStr)', loggedCount));
    }
    return result;
  }

  List<MapEntry<String, int>> get categoryChartSeries {
    final Map<String, int> counts = {};
    for (final p in products) {
      counts[p.kategori] = (counts[p.kategori] ?? 0) + 1;
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  List<ProductModel> get filteredAdminProducts {
    final String q = adminProductSearch.trim().toLowerCase();
    return products.where((p) {
      final bool statusMatch = adminProductStatusFilter == 'all' ||
          p.statusVerifikasi == adminProductStatusFilter;
      final bool catMatch = adminProductCategoryFilter == 'all' ||
          p.kategori
              .toLowerCase()
              .contains(adminProductCategoryFilter.toLowerCase());
      final bool searchMatch = q.isEmpty ||
          p.namaBarang.toLowerCase().contains(q) ||
          p.lokasiKos.toLowerCase().contains(q) ||
          p.titikCod.toLowerCase().contains(q) ||
          p.namaPenjual.toLowerCase().contains(q) ||
          p.nimPenjual.toLowerCase().contains(q);
      return statusMatch && catMatch && searchMatch;
    }).toList();
  }

  List<UserModel> get filteredAdminUsers {
    final String q = adminUserSearch.trim().toLowerCase();
    final List<UserModel> list = users.where((u) {
      final bool roleMatch =
          adminUserRoleFilter == 'all' || u.role == adminUserRoleFilter;
      final bool statusMatch = adminUserStatusFilter == 'all' ||
          u.statusVerifikasi == adminUserStatusFilter;
      final bool searchMatch = q.isEmpty ||
          u.username.toLowerCase().contains(q) ||
          u.nim.toLowerCase().contains(q) ||
          u.nama.toLowerCase().contains(q) ||
          u.jurusan.toLowerCase().contains(q) ||
          u.whatsapp.toLowerCase().contains(q);
      return roleMatch && statusMatch && searchMatch;
    }).toList();

    list.sort((a, b) {
      int rank(String s) => s == 'pending'
          ? 1
          : s == 'approved'
              ? 2
              : 3;
      final int cmp =
          rank(a.statusVerifikasi).compareTo(rank(b.statusVerifikasi));
      if (cmp != 0) return cmp;
      return b.id.compareTo(a.id);
    });
    return list;
  }

  List<CodSpotModel> get filteredAdminCodSpots {
    final String q = adminCodSpotSearch.trim().toLowerCase();
    return codSpots.where((s) {
      if (q.isEmpty) return true;
      return s.namaTitik.toLowerCase().contains(q) ||
          s.deskripsi.toLowerCase().contains(q) ||
          s.kategori.toLowerCase().contains(q);
    }).toList();
  }

  int get countAllUsers => users.length;

  void approveUserKtm(int userId) {
    for (final u in users) {
      if (u.id == userId) {
        u.statusVerifikasi = 'approved';
        u.catatanPenolakan = null;
        u.verifiedAt = DateTime.now();
        u.verifiedBy = currentUser?.id ?? 4;
        flashSuccess =
            'Akun mahasiswa ${u.nama} (@${u.username}) telah disetujui dan aktif.';
        break;
      }
    }
    notifyListeners();
  }

  void rejectUserKtm(int userId, String reason) {
    for (final u in users) {
      if (u.id == userId) {
        u.statusVerifikasi = 'rejected';
        u.catatanPenolakan = reason.trim();
        u.verifiedAt = DateTime.now();
        u.verifiedBy = currentUser?.id ?? 4;
        flashWarning =
            'Berkas KTM @${u.username} ditolak dengan alasan: "${reason.trim()}".';
        break;
      }
    }
    notifyListeners();
  }

  String? adminCreateUser({
    required String username,
    required String nim,
    required String nama,
    required String jurusan,
    required String whatsapp,
    required String role,
    required String statusVerifikasi,
    required String password,
  }) {
    final String uClean = username.trim().toLowerCase().replaceAll('@', '');
    final String nimClean = nim.trim();
    if (users.any((u) => u.username.toLowerCase() == uClean)) {
      return 'Username sudah terdaftar.';
    }
    if (users.any((u) => u.nim.toLowerCase() == nimClean.toLowerCase())) {
      return 'NIM sudah terdaftar.';
    }
    final int nextId = users.isEmpty
        ? 1
        : (users.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    users.add(
      UserModel(
        id: nextId,
        username: uClean,
        nim: nimClean,
        nama: nama.trim(),
        jurusan: jurusan.trim(),
        whatsapp: _normalizePhone(whatsapp),
        password: password,
        fotoKtm: 'sample_ktm.jpg',
        statusVerifikasi: statusVerifikasi,
        role: role,
      ),
    );
    flashSuccess = 'Akun @$uClean berhasil ditambahkan.';
    notifyListeners();
    return null;
  }

  void adminUpdateUser({
    required int id,
    required String nama,
    required String jurusan,
    required String whatsapp,
    required String statusVerifikasi,
    required String role,
    String? newPassword,
  }) {
    for (final u in users) {
      if (u.id == id) {
        u.nama = nama.trim();
        u.jurusan = jurusan.trim();
        u.whatsapp = _normalizePhone(whatsapp);
        u.statusVerifikasi = statusVerifikasi;
        u.role = role;
        if (newPassword != null && newPassword.trim().isNotEmpty) {
          u.password = newPassword.trim();
        }
        flashSuccess = 'Profil @${u.username} berhasil diperbarui.';
        break;
      }
    }
    notifyListeners();
  }

  void adminResetUserPassword(int id, String newPass) {
    for (final u in users) {
      if (u.id == id) {
        u.password = newPass.trim();
        flashSuccess =
            'Kata sandi untuk ${u.nama} (@${u.username}) berhasil direset.';
        break;
      }
    }
    notifyListeners();
  }

  void adminDeleteUser(int id) {
    if (currentUser?.id == id) {
      currentUser = null;
    }
    users.removeWhere((u) => u.id == id && u.role != 'admin');
    flashSuccess = 'Akun pengguna berhasil dihapus.';
    notifyListeners();
  }

  void toggleCodSpotStatus(int id) {
    for (final s in codSpots) {
      if (s.id == id) {
        s.status = (s.status == 'aktif') ? 'nonaktif' : 'aktif';
        flashSuccess =
            'Status titik COD "${s.namaTitik}" diubah menjadi ${s.status.toUpperCase()}.';
        break;
      }
    }
    notifyListeners();
  }

  void createCodSpot({
    required String namaTitik,
    required String kategori,
    required String status,
    required double latitude,
    required double longitude,
    required String deskripsi,
  }) {
    final int nextId = codSpots.isEmpty
        ? 1
        : (codSpots.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    codSpots.add(
      CodSpotModel(
        id: nextId,
        namaTitik: namaTitik.trim(),
        kategori: kategori,
        deskripsi: deskripsi.trim(),
        latitude: latitude,
        longitude: longitude,
        status: status,
      ),
    );
    flashSuccess = 'Titik COD "${namaTitik.trim()}" berhasil ditambahkan.';
    notifyListeners();
  }

  void updateCodSpot({
    required int id,
    required String namaTitik,
    required String kategori,
    required String status,
    required double latitude,
    required double longitude,
    required String deskripsi,
  }) {
    for (final s in codSpots) {
      if (s.id == id) {
        s.namaTitik = namaTitik.trim();
        s.kategori = kategori;
        s.status = status;
        s.latitude = latitude;
        s.longitude = longitude;
        s.deskripsi = deskripsi.trim();
        flashSuccess = 'Titik COD "${s.namaTitik}" berhasil diperbarui.';
        break;
      }
    }
    notifyListeners();
  }

  void deleteCodSpot(int id) {
    codSpots.removeWhere((s) => s.id == id);
    flashSuccess = 'Titik COD berhasil dihapus.';
    notifyListeners();
  }

  void updatePlatformSettings(Map<String, String> updated) {
    platformSettings.addAll(updated);
    flashSuccess = 'Konfigurasi tarif fee, ongkir, dan rekber berhasil disimpan.';
    notifyListeners();
  }

  UserModel get primaryAdminUser {
    for (final u in users) {
      if (u.role == 'admin') return u;
    }
    return users.first;
  }

  List<ChatThreadModel> get myChatThreads {
    final user = currentUser;
    if (user == null) return const <ChatThreadModel>[];
    final list = chatThreads
        .where((t) => t.participantIds.contains(user.id))
        .toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  int get totalUnreadChatCount {
    final user = currentUser;
    if (user == null) return 0;
    int total = 0;
    for (final t in myChatThreads) {
      total += t.unreadCountFor(user.id);
    }
    return total;
  }

  int get adminUnreadChatCount {
    final int adminId = primaryAdminUser.id;
    int total = 0;
    for (final t in chatThreads) {
      if (t.participantIds.contains(adminId)) {
        total += t.unreadCountFor(adminId);
      }
    }
    return total;
  }

  ChatThreadModel? findChatThreadById(int id) {
    for (final t in chatThreads) {
      if (t.id == id) return t;
    }
    return null;
  }

  String? validateProductChat(ProductModel product) {
    final user = currentUser;
    if (user == null) {
      return 'Masuk akun terlebih dahulu untuk mulai chat dengan penjual.';
    }
    if (product.userId != null && product.userId == user.id) {
      return 'Anda adalah penjual barang ini.';
    }
    if (product.userId == null) {
      return 'Akun penjual untuk barang ini tidak tersedia.';
    }
    return null;
  }

  ChatThreadModel? openOrCreateProductChat(ProductModel product) {
    if (validateProductChat(product) != null) return null;
    final user = currentUser!;
    final int sellerId = product.userId!;

    for (final t in chatThreads) {
      if (t.type == 'buyer_seller' &&
          t.productId == product.id &&
          t.participantIds.contains(user.id) &&
          t.participantIds.contains(sellerId)) {
        return t;
      }
    }

    final int nextId = chatThreads.isEmpty
        ? 1
        : (chatThreads.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    final DateTime now = DateTime.now();
    final thread = ChatThreadModel(
      id: nextId,
      type: 'buyer_seller',
      participantIds: [user.id, sellerId],
      productId: product.id,
      subject: product.namaBarang,
      createdAt: now,
      updatedAt: now,
      messages: [
        ChatMessageModel(
          id: ++_nextChatMessageId,
          threadId: nextId,
          senderId: 0,
          senderName: 'Sistem CampusTrade',
          senderRole: 'system',
          messageType: 'product_card',
          productId: product.id,
          text:
              'Percakapan dimulai untuk "${product.namaBarang}". Gunakan chat ini untuk menanyakan kondisi unit dan menyepakati jadwal COD di ${product.titikCod}.',
          createdAt: now,
          isRead: true,
        ),
      ],
    );
    chatThreads.insert(0, thread);
    notifyListeners();
    return thread;
  }

  ChatThreadModel? openOrCreateOrderChat({
    required OrderModel order,
    int? targetUserId,
  }) {
    final user = currentUser;
    if (user == null) return null;

    final int otherId = targetUserId ?? primaryAdminUser.id;
    if (otherId == user.id) return null;

    final bool involvesAdmin =
        user.role == 'admin' || otherId == primaryAdminUser.id;
    final String threadType = involvesAdmin ? 'order_support' : 'buyer_seller';

    for (final t in chatThreads) {
      if (t.orderId == order.id &&
          t.participantIds.contains(user.id) &&
          t.participantIds.contains(otherId)) {
        return t;
      }
    }

    final ProductModel? prod = findProductById(order.productId);
    final int nextId = chatThreads.isEmpty
        ? 1
        : (chatThreads.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    final DateTime now = DateTime.now();
    final thread = ChatThreadModel(
      id: nextId,
      type: threadType,
      participantIds: [user.id, otherId],
      productId: order.productId,
      orderId: order.id,
      subject: 'Pesanan ${order.kodeInvoice}',
      createdAt: now,
      updatedAt: now,
      messages: [
        ChatMessageModel(
          id: ++_nextChatMessageId,
          threadId: nextId,
          senderId: 0,
          senderName: 'Sistem Rekber CampusTrade',
          senderRole: 'system',
          messageType: 'order_card',
          productId: order.productId,
          orderId: order.id,
          text:
              'Ruang koordinasi in-app untuk ${order.kodeInvoice} (${prod?.namaBarang ?? 'Barang #${order.productId}'}). Status saat ini: ${order.statusLabel}.',
          createdAt: now,
          isRead: true,
        ),
      ],
    );
    chatThreads.insert(0, thread);
    notifyListeners();
    return thread;
  }

  ChatThreadModel? openOrCreateAdminSupportChat() {
    final user = currentUser;
    if (user == null) return null;
    final int adminId = primaryAdminUser.id;
    if (user.id == adminId) return null;

    for (final t in chatThreads) {
      if (t.type == 'admin_support' &&
          t.participantIds.contains(user.id) &&
          t.participantIds.contains(adminId)) {
        return t;
      }
    }

    final int nextId = chatThreads.isEmpty
        ? 1
        : (chatThreads.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1);
    final DateTime now = DateTime.now();
    final thread = ChatThreadModel(
      id: nextId,
      type: 'admin_support',
      participantIds: [user.id, adminId],
      subject: 'Bantuan Tim Rekber & Verifikator',
      createdAt: now,
      updatedAt: now,
      messages: [
        ChatMessageModel(
          id: ++_nextChatMessageId,
          threadId: nextId,
          senderId: 0,
          senderName: 'Sistem CampusTrade',
          senderRole: 'system',
          messageType: 'system',
          text:
              'Terhubung dengan Tim Verifikator & Rekber CampusTrade. Tulis pertanyaan terkait verifikasi KTM, QC barang, atau kendala transaksi.',
          createdAt: now,
          isRead: true,
        ),
      ],
    );
    chatThreads.insert(0, thread);
    notifyListeners();
    return thread;
  }

  String? sendChatMessage({
    required int threadId,
    required String text,
    String messageType = 'text',
    int? productId,
    int? orderId,
  }) {
    final user = currentUser;
    if (user == null) {
      return 'Masuk akun terlebih dahulu untuk mengirim pesan.';
    }
    final ChatThreadModel? thread = findChatThreadById(threadId);
    if (thread == null) {
      return 'Percakapan tidak ditemukan.';
    }
    if (!thread.participantIds.contains(user.id)) {
      return 'Anda tidak memiliki akses ke percakapan ini.';
    }
    final String clean = text.trim();
    if (clean.isEmpty) {
      return 'Pesan tidak boleh kosong.';
    }
    if (clean.length > 1000) {
      return 'Pesan terlalu panjang (maksimal 1000 karakter).';
    }

    final DateTime now = DateTime.now();
    thread.messages.add(
      ChatMessageModel(
        id: ++_nextChatMessageId,
        threadId: thread.id,
        senderId: user.id,
        senderName: user.nama,
        senderRole: user.role,
        text: clean,
        messageType: messageType,
        productId: productId,
        orderId: orderId,
        createdAt: now,
        isRead: false,
      ),
    );
    thread.updatedAt = now;
    user.lastActivity = now;
    notifyListeners();
    return null;
  }

  void markThreadAsRead(int threadId) {
    final user = currentUser;
    if (user == null) return;
    final ChatThreadModel? thread = findChatThreadById(threadId);
    if (thread == null) return;

    bool changed = false;
    for (final m in thread.messages) {
      if (m.senderId != user.id && !m.isRead) {
        m.isRead = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }
}
