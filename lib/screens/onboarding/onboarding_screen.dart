import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onFinished;

  const OnboardingScreen({super.key, this.onFinished});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding(AppState appState) {
    appState.setOnboardingCompleted(true);
    if (widget.onFinished != null) {
      widget.onFinished!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;

    final slides = [
      {
        'tagAr': 'صيدلية مرخصة • رعاية سريرية',
        'tagEn': 'Licensed Pharmacy • Clinical Care',
        'titleAr': 'مرحباً بك في صيدلية د. مها أحمد سليمان',
        'titleEn': 'Welcome to Dr. Maha Soliman Pharmacy',
        'descAr':
            'تجربة صيدلانية استثنائية تجمع بين الحفظ المبرد للأدوية والمراجعة السريرية الدقيقة لكافة الروشتات والاستشارات الطبية.',
        'descEn':
            'An exceptional apothecary experience blending certified cold-chain medication storage with meticulous clinical review of every prescription.',
        'icon': Icons.local_pharmacy_rounded,
        'image':
            'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      },
      {
        'tagAr': 'رفع فوري • مراجعة الجرعات',
        'tagEn': 'Instant Upload • Dosage Review',
        'titleAr': 'رفع الروشتات واستشارة الصيدلي المباشرة',
        'titleEn': 'Upload Prescriptions & Direct Pharmacist Consult',
        'descAr':
            'التقط صورة لروشتتك الطبية؛ سيقوم فريقنا الصيدلي بمراجعة التداخلات الدوائية والتأكد من توافر الجرعات قبل التجهيز.',
        'descEn':
            'Snap a clear photo of your prescription; our pharmacy team reviews clinical interactions and confirms stock before dispensing.',
        'icon': Icons.document_scanner_rounded,
        'image':
            'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      },
      {
        'tagAr': 'تتبع مباشر • توصيل مبرد',
        'tagEn': 'Live Tracking • Cold-Chain Delivery',
        'titleAr': 'مسار تتبع دوائي تفاعلي من ٨ مراحل',
        'titleEn': 'Interactive 8-Stage Clinical Order Tracking',
        'descAr':
            'تابع خطوات تجهيز دوائك من الاستلام وفحص الصيدلي وحتى خروج الشحنة في حقائب مبردة مخصصة لحفظ أمان المريض.',
        'descEn':
            'Monitor your medication from intake and pharmacist review to dispatch in temperature-regulated medical delivery bags.',
        'icon': Icons.timeline_rounded,
        'image':
            'https://images.unsplash.com/photo-1631549916768-4119b2e5f926?w=800',
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar: Language Selector & Skip
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Language Switcher Buttons (العربية / English)
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.4),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x00000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLangOption(
                          label: 'العربية',
                          isSelected: isArabic,
                          onTap: () {
                            if (!isArabic) appState.toggleLanguage();
                          },
                        ),
                        const SizedBox(width: 2),
                        _buildLangOption(
                          label: 'English',
                          isSelected: !isArabic,
                          onTap: () {
                            if (isArabic) appState.toggleLanguage();
                          },
                        ),
                      ],
                    ),
                  ),

                  // Skip Button
                  if (_currentPage < slides.length - 1)
                    TextButton(
                      onPressed: () => _finishOnboarding(appState),
                      child: Text(
                        isArabic ? 'تخطي' : 'Skip',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),

            // Onboarding PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  final slide = slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Editorial Hero Image Card with Icon Emblem
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              height: 280,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x00000000),
                                    blurRadius: 24,
                                    offset: Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.network(
                                  slide['image'] as String,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: AppColors.onSurfaceContainer,
                                    child: Center(
                                      child: Icon(
                                        slide['icon'] as IconData,
                                        size: 72,
                                        color: AppColors.onSurfaceFixed,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Floating Branding Badge
                            Positioned(
                              bottom: 12,
                              right: isArabic ? null : 12,
                              left: isArabic ? 12 : null,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.onSurface,
                                  borderRadius: BorderRadius.circular(100),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x00000000),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified_user_rounded,
                                      color: AppColors.tertiaryFixed,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isArabic
                                          ? slide['tagAr'] as String
                                          : slide['tagEn'] as String,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Title
                        Text(
                          isArabic
                              ? slide['titleAr'] as String
                              : slide['titleEn'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onSurface,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Description
                        Text(
                          isArabic
                              ? slide['descAr'] as String
                              : slide['descEn'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Controls (Dots & Action Button)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Smooth Dots Indicator
                  Row(
                    children: List.generate(
                      slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == i ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? AppColors.primary
                              : AppColors.outlineVariant.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                  ),

                  // Next / Start Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.onSurface,
                      foregroundColor: AppColors.onAccent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 14,
                      ),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      if (_currentPage < slides.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _finishOnboarding(appState);
                      }
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == slides.length - 1
                              ? (isArabic ? 'ابدأ الآن' : 'Get Started')
                              : (isArabic ? 'المتابعة' : 'Continue'),
                          style: const TextStyle(
                            color: AppColors.onAccent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isArabic
                              ? Icons.arrow_back_rounded
                              : Icons.arrow_forward_rounded,
                          color: AppColors.onAccent,
                          size: 18,
                        ),
                      ],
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

  Widget _buildLangOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.onSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
