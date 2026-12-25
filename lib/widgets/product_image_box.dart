import 'package:flutter/material.dart';
import '../theme/swiss_motion.dart';
import '../theme/swiss_theme.dart';

/// Komponen gambar produk dengan ukuran tereservasi (mencegah layout shift - R-40),
/// label aksesibilitas (R-39), status pemuatan (R-27), dan fallback bersih saat offline/pengujian.
class ProductImageBox extends StatelessWidget {
  final String imageUrl;
  final String productName;
  final String category;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double iconSize;

  const ProductImageBox({
    super.key,
    required this.imageUrl,
    required this.productName,
    required this.category,
    this.width,
    this.height,
    this.borderRadius,
    this.iconSize = 34,
  });

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Perabotan Kos':
        return Icons.bed_outlined;
      case 'Elektronik Kos':
        return Icons.electrical_services_outlined;
      case 'Gadget & Komputer':
        return Icons.laptop_chromebook_outlined;
      case 'Buku & Modul Kuliah':
        return Icons.menu_book_outlined;
      case 'Peralatan Masak & Makan':
        return Icons.soup_kitchen_outlined;
      case 'Kendaraan & Aksesoris':
        return Icons.two_wheeler_outlined;
      case 'Fashion & Seragam Kuliah':
        return Icons.checkroom_outlined;
      case 'Kebutuhan Harian & Hobi':
        return Icons.sports_tennis_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    final String trimmed = imageUrl.trim();

    if (trimmed.isEmpty) {
      content = _buildFallback();
    } else {
      content = Image.network(
        trimmed,
        width: width,
        height: height,
        fit: BoxFit.cover,
        semanticLabel: 'Foto $productName',
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || SwissMotion.reduceMotion(context)) {
            return child;
          }
          return AnimatedOpacity(
            opacity: frame == null ? 0.0 : 1.0,
            duration: SwissMotion.normal,
            curve: SwissMotion.curveOut,
            child: child,
          );
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFF1F5F9),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: SwissColors.rauschCoral,
                  ),
                ),
                if ((height == null || height! >= 110)) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Memuat foto...',
                    style: SwissTheme.sans(size: 10, color: SwissColors.inkMuted),
                  ),
                ],
              ],
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    if (borderRadius != null) {
      return Semantics(
        image: true,
        label: 'Foto produk $productName ($category)',
        child: ClipRRect(
          borderRadius: borderRadius!,
          child: SizedBox(width: width, height: height, child: content),
        ),
      );
    }

    return Semantics(
      image: true,
      label: 'Foto produk $productName ($category)',
      child: SizedBox(width: width, height: height, child: content),
    );
  }

  Widget _buildFallback() {
    final bool compact = (width != null && width! < 90) ||
        (height != null && height! < 90);

    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      padding: EdgeInsets.all(compact ? 6 : 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            categoryIcon(category),
            size: compact ? 22 : iconSize,
            color: SwissColors.rauschCoral,
          ),
          if (!compact) ...[
            const SizedBox(height: 6),
            Text(
              category,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SwissTheme.sans(
                size: 10,
                weight: FontWeight.w600,
                color: SwissColors.inkSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
