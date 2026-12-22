import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/swiss_theme.dart';

/// ============================================================================
/// 404 NOT FOUND SCREEN
/// ============================================================================
class NotFoundScreen extends StatefulWidget {
  final CampusTradeState appState;
  const NotFoundScreen({super.key, required this.appState});

  @override
  State<NotFoundScreen> createState() => _NotFoundScreenState();
}

class _NotFoundScreenState extends State<NotFoundScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SwissColors.canvasWarm,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: SwissColors.canvasPure,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: SwissColors.borderHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: SwissColors.rose50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: SwissColors.rose200),
                    ),
                    child: Text(
                      'STATUS 404: HALAMAN TIDAK DITEMUKAN',
                      style: SwissTheme.mono(
                        size: 10,
                        weight: FontWeight.w700,
                        color: SwissColors.dangerRose,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '404.',
                    style: SwissTheme.display(
                      size: 44,
                      color: SwissColors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Halaman atau Barang Tidak Tersedia',
                    style: SwissTheme.display(
                      size: 17,
                      color: SwissColors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tautan yang Anda tuju kemungkinan sudah ditarik dari katalog karena unit terjual, atau alamat halaman tidak terdaftar di CampusTrade.',
                    style: SwissTheme.sans(
                      size: 12,
                      color: SwissColors.inkSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Cari Barang di Katalog',
                    style: SwissTheme.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: SwissColors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: TextField(
                            controller: _searchCtrl,
                            textAlignVertical: TextAlignVertical.center,
                            style: SwissTheme.sans(
                              size: 12,
                              color: SwissColors.inkPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Kasur, dispenser, meja lipat...',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          widget.appState.setSearchKeyword(_searchCtrl.text);
                          widget.appState.navigateTo('catalog');
                        },
                        child: const Text('Cari'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => widget.appState.navigateTo('catalog'),
                      child: const Text('Kembali ke Katalog Utama'),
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
