import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';

/// ============================================================================
/// AUTH SCREEN (MASUK AKUN, DAFTAR KTM MAHASISWA, & PULIHKAN KATA SANDI)
/// ============================================================================
class AuthScreen extends StatefulWidget {
  final CampusTradeState appState;
  final String initialTab;
  final String? redirectReason;
  final bool stayOnCatalogForAdmin;

  const AuthScreen({
    super.key,
    required this.appState,
    this.initialTab = 'login',
    this.redirectReason,
    this.stayOnCatalogForAdmin = false,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late String _tab; // 'login', 'register', 'reset'
  bool _obscurePass = true;
  String? _errorMsg;
  String? _successMsg;

  // Login controllers
  final _loginIdCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();

  // Register controllers
  final _regUsernameCtrl = TextEditingController();
  final _regNimCtrl = TextEditingController();
  final _regNamaCtrl = TextEditingController();
  final _regWaCtrl = TextEditingController();
  final _regPassCtrl = TextEditingController();
  String _regJurusan = 'Teknik Informatika (Fasilkom)';

  // Reset Password controllers
  final _resetNimCtrl = TextEditingController();
  final _resetWaCtrl = TextEditingController();
  final _resetNewPassCtrl = TextEditingController();
  final _resetConfirmPassCtrl = TextEditingController();

  static const List<String> _jurusanList = [
    'Teknik Informatika (Fasilkom)',
    'Sistem Informasi (Fasilkom)',
    'Sistem Komputer (Fasilkom)',
    'Manajemen Informatika (Fasilkom)',
    'Manajemen (FEB)',
    'Akuntansi (FEB)',
    'Teknik Sipil (Fakultas Teknik)',
    'Teknik Industri (Fakultas Teknik)',
    'Desain Komunikasi Visual (DKV)',
    'Psikologi',
  ];

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  void dispose() {
    _loginIdCtrl.dispose();
    _loginPassCtrl.dispose();
    _regUsernameCtrl.dispose();
    _regNimCtrl.dispose();
    _regNamaCtrl.dispose();
    _regWaCtrl.dispose();
    _regPassCtrl.dispose();
    _resetNimCtrl.dispose();
    _resetWaCtrl.dispose();
    _resetNewPassCtrl.dispose();
    _resetConfirmPassCtrl.dispose();
    super.dispose();
  }

  void _handleLogin() {
    setState(() {
      _errorMsg = null;
      _successMsg = null;
    });

    final error = widget.appState.login(
      _loginIdCtrl.text.trim(),
      _loginPassCtrl.text.trim(),
      stayOnCatalog: widget.stayOnCatalogForAdmin,
    );

    if (error != null) {
      setState(() => _errorMsg = error);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: SwissColors.verifiedEmerald,
          content: Text(
            'Selamat datang, ${widget.appState.currentUser?.nama}!',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  void _quickLogin(String id, String pass) {
    _loginIdCtrl.text = id;
    _loginPassCtrl.text = pass;
    _handleLogin();
  }

  void _handleRegister() {
    setState(() {
      _errorMsg = null;
      _successMsg = null;
    });

    final error = widget.appState.registerStudent(
      username: _regUsernameCtrl.text.trim(),
      nim: _regNimCtrl.text.trim(),
      nama: _regNamaCtrl.text.trim(),
      jurusan: _regJurusan,
      whatsapp: _regWaCtrl.text.trim(),
      password: _regPassCtrl.text.trim(),
      ktmFileName: 'ktm_${_regNimCtrl.text.trim()}.jpg',
    );

    if (error != null) {
      setState(() => _errorMsg = error);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: SwissColors.verifiedEmerald,
          content: Text(
            'Pendaftaran berhasil. Anda sudah dapat berbelanja via Rekber sambil menunggu verifikasi KTM.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  void _handleResetPassword() {
    setState(() {
      _errorMsg = null;
      _successMsg = null;
    });

    final error = widget.appState.resetStudentPassword(
      nim: _resetNimCtrl.text,
      whatsapp: _resetWaCtrl.text,
      newPassword: _resetNewPassCtrl.text,
      confirmPassword: _resetConfirmPassCtrl.text,
    );

    if (error != null) {
      setState(() => _errorMsg = error);
    } else {
      setState(() {
        _tab = 'login';
        _loginIdCtrl.text = _resetNimCtrl.text.trim();
        _loginPassCtrl.clear();
        _successMsg =
            'Kata sandi baru telah disimpan. Silakan masuk menggunakan kata sandi baru Anda.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isDesktop = screenWidth >= 960;

    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      appBar: AppBar(
        backgroundColor: SwissColors.canvasPure,
        elevation: 0,
        scrolledUnderElevation: 1,
        title: Text(
          'Akun Mahasiswa UPI YPTK',
          style: SwissTheme.display(size: 16, weight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: SwissColors.inkPrimary),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 24 : 20,
            vertical: 24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              _buildBrandHeader(),
              const SizedBox(height: 18),
              if (widget.redirectReason != null &&
                  widget.redirectReason!.trim().isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SwissColors.amber50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: SwissColors.amber300),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        color: SwissColors.cautionAmber,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.redirectReason!,
                          style: SwissTheme.sans(
                            size: 11.5,
                            weight: FontWeight.w600,
                            color: SwissColors.amber900,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _buildSegmentedTab(),
              const SizedBox(height: 18),
              if (_errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SwissColors.rose50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: SwissColors.rose200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: SwissColors.dangerRose,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMsg!,
                          style: SwissTheme.sans(
                            size: 11.5,
                            color: SwissColors.dangerRose,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (_successMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SwissColors.emerald50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: SwissColors.emerald200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline,
                        color: SwissColors.verifiedEmerald,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _successMsg!,
                          style: SwissTheme.sans(
                            size: 11.5,
                            color: SwissColors.emerald900,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: SwissColors.canvasPure,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SwissColors.borderHairline),
                ),
                child: _tab == 'login'
                    ? _buildLoginForm()
                    : (_tab == 'register'
                        ? _buildRegisterForm()
                        : _buildResetPasswordForm()),
              ),
              const SizedBox(height: 20),
              if (_tab == 'login') _buildDemoLoginBox(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: SwissColors.rauschCoral,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 30),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'CampusTrade',
          style: SwissTheme.display(size: 20, weight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Bursa Inventaris & Perabotan Kos Mahasiswa Terverifikasi',
          textAlign: TextAlign.center,
          style: SwissTheme.sans(size: 12, color: SwissColors.inkSecondary),
        ),
      ],
    );
  }

  Widget _buildSegmentedTab() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildSegmentItem('login', 'Masuk'),
          _buildSegmentItem('register', 'Daftar KTM'),
          _buildSegmentItem('reset', 'Lupa Sandi'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(String key, String label) {
    final bool active = _tab == key;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _tab = key;
          _errorMsg = null;
          _successMsg = null;
        }),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? SwissColors.canvasPure : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            style: SwissTheme.display(
              size: 12.5,
              weight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? SwissColors.inkPrimary : SwissColors.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('Username atau NIM Mahasiswa *'),
        TextField(
          controller: _loginIdCtrl,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Contoh: iqbal_m atau 24101152610172',
            prefixIcon: Icon(Icons.person_outline, size: 18),
          ),
        ),
        const SizedBox(height: 14),
        _buildLabel('Kata Sandi *'),
        TextField(
          controller: _loginPassCtrl,
          obscureText: _obscurePass,
          onSubmitted: (_) => _handleLogin(),
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: InputDecoration(
            hintText: 'Masukkan kata sandi akun',
            prefixIcon: const Icon(Icons.lock_outline, size: 18),
            suffixIcon: IconButton(
              tooltip: _obscurePass
                  ? 'Tampilkan kata sandi'
                  : 'Sembunyikan kata sandi',
              icon: Icon(
                _obscurePass ? Icons.visibility_off : Icons.visibility,
                size: 18,
              ),
              onPressed: () => setState(() => _obscurePass = !_obscurePass),
            ),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: _handleLogin,
          icon: const Icon(Icons.login, size: 18),
          label: const Text('Masuk ke Akun'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('Username Pilihan (Unik) *'),
        TextField(
          controller: _regUsernameCtrl,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Contoh: rina_fasilkom',
            prefixIcon: Icon(Icons.alternate_email, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('NIM Mahasiswa (8-18 Digit) *'),
        TextField(
          controller: _regNimCtrl,
          keyboardType: TextInputType.number,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Contoh: 24101152610199',
            prefixIcon: Icon(Icons.badge_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Nama Lengkap Sesuai KTM *'),
        TextField(
          controller: _regNamaCtrl,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Masukkan nama lengkap mahasiswa',
            prefixIcon: Icon(Icons.person_outline, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Program Studi / Jurusan *'),
        DropdownButtonFormField<String>(
          initialValue: _regJurusan,
          isExpanded: true,
          items: _jurusanList
              .map(
                (j) => DropdownMenuItem(
                  value: j,
                  child: Text(
                    j,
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
            if (val != null) setState(() => _regJurusan = val);
          },
        ),
        const SizedBox(height: 12),
        _buildLabel('Nomor WhatsApp Aktif *'),
        TextField(
          controller: _regWaCtrl,
          keyboardType: TextInputType.phone,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Contoh: 081234567890',
            prefixIcon: Icon(Icons.phone_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Kata Sandi Baru (Min. 6 Karakter) *'),
        TextField(
          controller: _regPassCtrl,
          obscureText: _obscurePass,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Buat kata sandi akun',
            prefixIcon: Icon(Icons.lock_outline, size: 18),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: SwissColors.emerald50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: SwissColors.emerald200),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: SwissColors.verifiedEmerald,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Akun baru langsung dapat berbelanja via Rekber. Fitur jual barang aktif setelah berkas KTM disetujui Admin.',
                  style: SwissTheme.sans(
                    size: 11,
                    color: SwissColors.emerald900,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _handleRegister,
          icon: const Icon(Icons.how_to_reg_outlined, size: 18),
          label: const Text('Daftar Akun Mahasiswa'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildResetPasswordForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLabel('NIM Mahasiswa Terdaftar *'),
        TextField(
          controller: _resetNimCtrl,
          keyboardType: TextInputType.number,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Masukkan NIM akun Anda',
            prefixIcon: Icon(Icons.badge_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Nomor WhatsApp Terdaftar *'),
        TextField(
          controller: _resetWaCtrl,
          keyboardType: TextInputType.phone,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Contoh: 081234567890',
            prefixIcon: Icon(Icons.phone_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Kata Sandi Baru *'),
        TextField(
          controller: _resetNewPassCtrl,
          obscureText: true,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Minimal 6 karakter',
            prefixIcon: Icon(Icons.lock_reset_outlined, size: 18),
          ),
        ),
        const SizedBox(height: 12),
        _buildLabel('Ulangi Kata Sandi Baru *'),
        TextField(
          controller: _resetConfirmPassCtrl,
          obscureText: true,
          style: SwissTheme.sans(size: 12.5, color: SwissColors.inkPrimary),
          decoration: const InputDecoration(
            hintText: 'Ketik ulang kata sandi baru',
            prefixIcon: Icon(Icons.lock_outline, size: 18),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: _handleResetPassword,
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Perbarui Kata Sandi'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDemoLoginBox() {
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
            'AKUN DEMO PENGUJIAN ALUR',
            style: SwissTheme.mono(
              size: 10,
              weight: FontWeight.w700,
              color: SwissColors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih salah satu akun pengujian di bawah untuk mencoba alur belanja, jual barang, atau konsol Admin:',
            style: SwissTheme.sans(size: 11, color: SwissColors.inkSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _quickLogin('okta_kr', 'password'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Pembeli / Penjual',
                        style: SwissTheme.display(
                            size: 11.5, weight: FontWeight.w700),
                      ),
                      Text(
                        '@okta_kr',
                        style: SwissTheme.mono(
                            size: 10, color: SwissColors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _quickLogin('iqbal_m', 'password'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Mahasiswa 1',
                        style: SwissTheme.display(
                            size: 11.5, weight: FontWeight.w700),
                      ),
                      Text(
                        '@iqbal_m',
                        style: SwissTheme.mono(
                            size: 10, color: SwissColors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _quickLogin('admin', 'admin123'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: SwissColors.escrowIndigo),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Admin CMS',
                        style: SwissTheme.display(
                          size: 11.5,
                          weight: FontWeight.w700,
                          color: SwissColors.escrowIndigo,
                        ),
                      ),
                      Text(
                        '@admin',
                        style: SwissTheme.mono(
                          size: 10,
                          color: SwissColors.escrowIndigo,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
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
