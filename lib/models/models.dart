import 'dart:math' as math;

/// ============================================================================
/// DATA MODELS: CAMPUSTRADE UPI YPTK PADANG
/// ============================================================================

class UserModel {
  final int id;
  final String username;
  final String nim;
  String nama;
  String jurusan;
  String whatsapp;
  String password;
  String? fotoKtm;
  String statusVerifikasi; // 'pending', 'approved', 'rejected'
  String? catatanPenolakan;
  DateTime? verifiedAt;
  int? verifiedBy;
  String role; // 'mahasiswa', 'admin'
  DateTime lastActivity;
  DateTime createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.nim,
    required this.nama,
    required this.jurusan,
    required this.whatsapp,
    required this.password,
    this.fotoKtm,
    this.statusVerifikasi = 'pending',
    this.catatanPenolakan,
    this.verifiedAt,
    this.verifiedBy,
    this.role = 'mahasiswa',
    DateTime? lastActivity,
    DateTime? createdAt,
  })  : lastActivity = lastActivity ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  String get initials {
    final String clean = nama.trim();
    if (clean.isEmpty) return 'CT';
    final List<String> parts =
        clean.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (clean.length == 1) return clean.toUpperCase();
    return clean.substring(0, 2).toUpperCase();
  }

  String get noWa => whatsapp;
  set noWa(String val) => whatsapp = val;
}

class CodSpotModel {
  final int id;
  String namaTitik;
  String kategori; // 'dalam_kampus', 'luar_kampus', 'publik_terpantau'
  String deskripsi;
  double latitude;
  double longitude;
  String status; // 'aktif', 'nonaktif'
  DateTime createdAt;

  CodSpotModel({
    required this.id,
    required this.namaTitik,
    this.kategori = 'dalam_kampus',
    required this.deskripsi,
    required this.latitude,
    required this.longitude,
    this.status = 'aktif',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get categoryTag {
    switch (kategori) {
      case 'dalam_kampus':
        return 'ZONA KAMPUS';
      case 'luar_kampus':
        return 'PERIMETER GERBANG';
      case 'publik_terpantau':
        return 'AREA PUBLIK 24J';
      default:
        return kategori.toUpperCase();
    }
  }
}

class ProductModel {
  final int id;
  final int? userId;
  String namaBarang;
  String kategori;
  int harga;
  int hargaAsli;
  String kondisi;
  String lokasiKos;
  String titikCod;
  double latitude;
  double longitude;
  String metodePengiriman; // 'semua', 'jemput_mandiri', 'kurir_admin'
  int biayaVerifikasi;
  int biayaOngkir;
  String catatanQcAdmin;
  String deskripsi;
  String foto;
  String statusVerifikasi; // 'pending', 'approved', 'rejected'
  bool terjual; // true jika barang sedang dalam pesanan aktif / sudah terjual
  DateTime createdAt;

  // Joined Seller Details
  String namaPenjual;
  String nimPenjual;
  String jurusanPenjual;
  String waPenjual;

  static const double campusLat = -0.9575;
  static const double campusLng = 100.3972;

  ProductModel({
    required this.id,
    this.userId,
    required this.namaBarang,
    required this.kategori,
    required this.harga,
    required this.hargaAsli,
    required this.kondisi,
    required this.lokasiKos,
    required this.titikCod,
    this.latitude = campusLat,
    this.longitude = campusLng,
    this.metodePengiriman = 'semua',
    this.biayaVerifikasi = 5000,
    this.biayaOngkir = 10000,
    this.catatanQcAdmin = 'Lolos kurasi fisik tim admin.',
    required this.deskripsi,
    required this.foto,
    this.statusVerifikasi = 'approved',
    this.terjual = false,
    DateTime? createdAt,
    this.namaPenjual = 'Mahasiswa UPI YPTK',
    this.nimPenjual = '-',
    this.jurusanPenjual = 'Teknik Informatika (Fasilkom)',
    this.waPenjual = '6281234567890',
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isAvailable => statusVerifikasi == 'approved' && !terjual;

  bool get allowsPickup =>
      metodePengiriman == 'semua' || metodePengiriman == 'jemput_mandiri';

  bool get allowsCourier =>
      metodePengiriman == 'semua' || metodePengiriman == 'kurir_admin';

  int get effectiveOriginalPrice =>
      hargaAsli > harga ? hargaAsli : harga;

  int get savingsPercent {
    if (hargaAsli <= harga || hargaAsli <= 0) return 0;
    return ((1.0 - (harga / hargaAsli)) * 100).round().clamp(1, 95);
  }

  double get distanceToCampusKm =>
      calculateDistance(campusLat, campusLng, latitude, longitude);

  /// Rumus Haversine dalam Kilometer
  static double calculateDistance(
      double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371.0;
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final double dist = earthRadius * c;
    return (dist * 100).roundToDouble() / 100.0;
  }

  static double _deg2rad(double deg) => deg * (math.pi / 180.0);
}

class CartItemModel {
  final int productId;
  bool isSelected;
  final DateTime addedAt;

  CartItemModel({
    required this.productId,
    this.isSelected = true,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();
}

class OrderModel {
  final int id;
  final String kodeInvoice;
  final int productId;
  final int? buyerId;
  final int? sellerId;
  final String metodePenyerahan; // 'jemput_admin', 'antar_admin'
  final String metodePembayaran; // 'rekber_transfer', 'rekber_qris', 'cod_tunai_pos'
  String titikCod;
  String? alamatAntar;
  String jadwalSerahTerima;
  final String namaPenerima;
  final String kontakPenerima;
  final String catatanPembeli;
  final int hargaBarang;
  final int feeAdmin;
  final int ongkir;
  final int totalBayar;
  // 'menunggu_pembayaran', 'diajukan', 'verifikasi_admin', 'dijadwalkan', 'selesai', 'dibatalkan'
  String status;
  String? buktiPembayaranRef;
  String? alasanBatal;
  final DateTime createdAt;
  DateTime updatedAt;

  OrderModel({
    required this.id,
    String? kodeInvoice,
    required this.productId,
    this.buyerId,
    this.sellerId,
    required this.metodePenyerahan,
    this.metodePembayaran = 'rekber_transfer',
    required this.titikCod,
    this.alamatAntar,
    this.jadwalSerahTerima = 'Sore Selesai Kuliah (16.00 - 17.30 WIB)',
    this.namaPenerima = 'Mahasiswa Terverifikasi',
    this.kontakPenerima = '-',
    this.catatanPembeli = '',
    required this.hargaBarang,
    required this.feeAdmin,
    required this.ongkir,
    required this.totalBayar,
    this.status = 'diajukan',
    this.buktiPembayaranRef,
    this.alasanBatal,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : kodeInvoice = kodeInvoice ??
            'INV/CT-${id.toString().padLeft(4, '0')}',
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? (createdAt ?? DateTime.now());

  String get paymentMethodLabel {
    switch (metodePembayaran) {
      case 'rekber_transfer':
        return 'Transfer Rekber Bank Nagari / BSI';
      case 'rekber_qris':
        return 'QRIS & E-Wallet Rekber (DANA / GoPay)';
      case 'cod_tunai_pos':
        return 'Tunai Terverifikasi di Pos Rekber Kampus';
      default:
        return metodePembayaran;
    }
  }

  String get deliveryMethodLabel {
    return metodePenyerahan == 'antar_admin'
        ? 'Diantar Kurir Mahasiswa ke Kos'
        : 'Jemput Mandiri di Titik COD Kampus';
  }

  String get statusLabel {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Menunggu Pembayaran';
      case 'diajukan':
        return 'Menunggu Konfirmasi Admin';
      case 'verifikasi_admin':
        return 'Verifikasi Pembayaran & QC';
      case 'dijadwalkan':
        return metodePenyerahan == 'antar_admin'
            ? 'Sedang Diantar Kurir'
            : 'Siap Serah Terima COD';
      case 'selesai':
        return 'Pesanan Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status.toUpperCase();
    }
  }

  int get progressStep {
    switch (status) {
      case 'menunggu_pembayaran':
        return 0;
      case 'diajukan':
      case 'verifikasi_admin':
        return 1;
      case 'dijadwalkan':
        return 2;
      case 'selesai':
        return 3;
      case 'dibatalkan':
      default:
        return -1;
    }
  }
}

class VisitorLogModel {
  final int id;
  final String ipAddress;
  final String pageUrl;
  final int? userId;
  final DateTime visitedAt;

  VisitorLogModel({
    required this.id,
    required this.ipAddress,
    required this.pageUrl,
    this.userId,
    required this.visitedAt,
  });
}

class ChatMessageModel {
  final int id;
  final int threadId;
  final int senderId;
  final String senderName;
  final String senderRole; // 'mahasiswa', 'admin', 'system'
  final String text;
  // 'text', 'product_card', 'order_card', 'system'
  final String messageType;
  final int? productId;
  final int? orderId;
  final DateTime createdAt;
  bool isRead;

  ChatMessageModel({
    required this.id,
    required this.threadId,
    required this.senderId,
    required this.senderName,
    this.senderRole = 'mahasiswa',
    required this.text,
    this.messageType = 'text',
    this.productId,
    this.orderId,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();
}

class ChatThreadModel {
  final int id;
  // 'buyer_seller', 'order_support', 'admin_support'
  final String type;
  final List<int> participantIds;
  final int? productId;
  final int? orderId;
  String subject;
  final DateTime createdAt;
  DateTime updatedAt;
  final List<ChatMessageModel> messages;

  ChatThreadModel({
    required this.id,
    required this.type,
    required this.participantIds,
    this.productId,
    this.orderId,
    required this.subject,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ChatMessageModel>? messages,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? (createdAt ?? DateTime.now()),
        messages = messages ?? <ChatMessageModel>[];

  ChatMessageModel? get lastMessage =>
      messages.isEmpty ? null : messages.last;

  int unreadCountFor(int userId) {
    return messages
        .where((m) =>
            m.senderId != userId &&
            m.senderRole != 'system' &&
            !m.isRead)
        .length;
  }

  int? otherParticipantId(int myUserId) {
    for (final pid in participantIds) {
      if (pid != myUserId) return pid;
    }
    return null;
  }

  String get typeLabel {
    switch (type) {
      case 'buyer_seller':
        return 'Chat Produk';
      case 'order_support':
        return 'Koordinasi Rekber';
      case 'admin_support':
        return 'Bantuan Admin';
      default:
        return 'Pesan';
    }
  }
}
