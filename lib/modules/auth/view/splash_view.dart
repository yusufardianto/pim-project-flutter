import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/config/app_config.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Halaman Splash Screen pembuka aplikasi **Sales Tracker**.
///
/// Menampilkan:
/// - Latar belakang putih bersih (`#FFFFFF`) sesuai standar desain ramah senior.
/// - Logo ikon toko (`Icons.store_mall_directory_rounded`) berlatar Deep Maroon
///   (`#930031`) dengan animasi kilau **shimmer** yang halus.
/// - Teks judul **Sales Tracker** berkilau + indikator status singkat.
/// - Otomatis mengecek sesi login persisten Supabase, lalu mengarahkan ke
///   [AppRoutes.home] jika sudah masuk atau [AppRoutes.login] jika belum.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with TickerProviderStateMixin {
  late final AnimationController _shimmerController;
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Animasi shimmer berulang secara halus
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    // Animasi masuk lembut (fade + sedikit scale)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );

    _entranceController.forward();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    // Jalankan jeda splash minimal 1,8 detik paralel dengan cek sesi pengguna
    final results = await Future.wait<dynamic>([
      Future<void>.delayed(const Duration(milliseconds: 1800)),
      Get.find<ApiService>().getCurrentUser(),
    ]);

    if (!mounted) return;

    final currentUser = results[1];
    if (currentUser != null) {
      Get.offAllNamed(AppRoutes.home);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo box #930031 dengan efek shimmer melintas di atasnya
                    _buildShimmerLogo(),
                    const SizedBox(height: 24),

                    // Judul aplikasi dengan efek kilau shimmer halus
                    _ShimmerSweep(
                      controller: _shimmerController,
                      baseColor: AppColors.primary,
                      highlightColor: AppColors.secondary,
                      child: Text(
                        AppConfig.appName,
                        textAlign: TextAlign.center,
                        style: AppTheme.pageTitle.copyWith(
                          fontSize: 28,
                          color: AppColors.primary,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Catat Kunjungan & Pantau Penjualan',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodySecondary.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 36),

                    // Bar shimmer tipis sebagai indikator loading elegan
                    _buildShimmerLoadingBar(),
                    const SizedBox(height: 12),
                    Text(
                      'Menyiapkan aplikasi...',
                      style: GoogleFonts.openSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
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

  /// Logo utama menggunakan ikon `Icons.store_mall_directory_rounded`
  /// berlatar `#930031` dengan lapisan kilau cahaya shimmer.
  Widget _buildShimmerLogo() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: 104,
        height: 104,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.store_mall_directory_rounded,
                size: 54,
                color: AppColors.onPrimary,
              ),
            ),

            // Lapisan kilau shimmer miring yang melintasi logo
            AnimatedBuilder(
              animation: _shimmerController,
              builder: (context, _) {
                final slide = (_shimmerController.value * 2.6) - 1.3;
                return Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(slide - 0.5, -0.6),
                        end: Alignment(slide + 0.5, 0.6),
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(alpha: 0.32),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Progress bar shimmer lembut di bawah teks.
  Widget _buildShimmerLoadingBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 180,
        height: 7,
        child: AnimatedBuilder(
          animation: _shimmerController,
          builder: (context, _) {
            final slide = (_shimmerController.value * 2.4) - 1.2;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(slide - 0.6, 0),
                  end: Alignment(slide + 0.6, 0),
                  colors: const [
                    AppColors.infoSurface,
                    AppColors.primary,
                    AppColors.infoSurface,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Widget pembungkus `ShaderMask` untuk memberikan kilau shimmer pada teks.
class _ShimmerSweep extends StatelessWidget {
  const _ShimmerSweep({
    required this.controller,
    required this.baseColor,
    required this.highlightColor,
    required this.child,
  });

  final AnimationController controller;
  final Color baseColor;
  final Color highlightColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final slide = (controller.value * 2.6) - 1.3;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(slide - 0.45, 0),
              end: Alignment(slide + 0.45, 0),
              colors: [
                baseColor,
                highlightColor,
                baseColor,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: child,
    );
  }
}
