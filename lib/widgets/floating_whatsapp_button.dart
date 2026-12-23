import 'package:flutter/material.dart';
import '../core/utils/whatsapp_helper.dart';

/// زر واتساب عائم مفرد (أيقونة دائرية أنيقة) ومتحرك بالكامل (Draggable)
/// يمكن للمستخدم سحبه بإصبعه بحرية إلى أي مكان على الشاشة ليفسح المجال للنصوص والمدخلات.
class FloatingWhatsAppButton extends StatefulWidget {
  const FloatingWhatsAppButton({super.key});

  @override
  State<FloatingWhatsAppButton> createState() => _FloatingWhatsAppButtonState();
}

class _FloatingWhatsAppButtonState extends State<FloatingWhatsAppButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  // إحداثيات موضع الزر على الشاشة (قابلة للتحريك الحر)
  Offset? _position;
  bool _isDragging = false;
  bool _isDockedEdge = false; // هل تم تصغيره في حافة الشاشة

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _showWhatsAppQuickSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // رأس النافذة
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFF25D366),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x3325D366),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chat_bubble_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'صيدلية د. مها • تواصل واتساب فوري',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF105B45),
                            ),
                          ),
                          SizedBox(height: 2),
                          Row(
                            children: [
                              Text(
                                '01034677545',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF25D366),
                                  letterSpacing: 1.1,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                '• متاح 24/7',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF757575),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(height: 24),

                // تفاصيل
                const Text(
                  'تواصل مباشرة مع الصيدلانية د. مها لطلب الأدوية، أو الاستفسار عن الجرعات، أو إرسال صور الروشتات وعلب الأدوية لتجهيزها فوراً لقرية بساط كريم الدين.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF424242),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),

                // زر محادثة واتساب المباشرة
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    WhatsAppHelper.openWhatsApp(context: context);
                  },
                  icon: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 20),
                  label: const Text(
                    'فتح محادثة واتساب (01034677545)',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 10),

                // زر الاتصال الهاتفي
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF105B45),
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: Color(0xFF105B45)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    WhatsAppHelper.makePhoneCall(context: context);
                  },
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 20),
                  label: const Text(
                    'اتصال هاتفي مباشر (01034677545)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    const double buttonSize = 54.0;
    const double minX = 8.0;
    final double maxX = screenSize.width - buttonSize - 8.0;
    final double minY = padding.top + 60.0;
    final double maxY = screenSize.height - padding.bottom - 110.0;

    // الموضع المبدئي: أسفل يمين الشاشة (أو يسار في العربية)
    _position ??= Offset(
      Directionality.of(context) == TextDirection.rtl ? minX : maxX,
      maxY - 20.0,
    );

    // التأكد من بقاء الزر داخل حدود الشاشة عند تدوير الجهاز
    final clampedX = _position!.dx.clamp(minX, maxX);
    final clampedY = _position!.dy.clamp(minY, maxY);
    final currentPos = Offset(clampedX, clampedY);

    return Positioned(
      left: currentPos.dx,
      top: currentPos.dy,
      child: GestureDetector(
        onPanStart: (_) {
          setState(() => _isDragging = true);
        },
        onPanUpdate: (details) {
          setState(() {
            _position = Offset(
              (_position!.dx + details.delta.dx).clamp(minX, maxX),
              (_position!.dy + details.delta.dy).clamp(minY, maxY),
            );
          });
        },
        onPanEnd: (details) {
          setState(() {
            _isDragging = false;
            // محاذاة تلقائية سلسة لأقرب حافة (يمين أو يسار) لعدم مضايقة وسط الشاشة
            final snapToLeft = _position!.dx < (screenSize.width / 2);
            _position = Offset(
              snapToLeft ? minX : maxX,
              _position!.dy.clamp(minY, maxY),
            );
          });
        },
        child: Material(
          color: Colors.transparent,
          child: ScaleTransition(
            scale: _isDragging ? const AlwaysStoppedAnimation(1.12) : _scaleAnimation,
            child: InkWell(
              borderRadius: BorderRadius.circular(buttonSize / 2),
              onTap: () => _showWhatsAppQuickSheet(context),
              onLongPress: () {
                setState(() => _isDockedEdge = !_isDockedEdge);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: _isDockedEdge ? 36 : buttonSize,
                height: buttonSize,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF25D366), Color(0xFF128C7E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(buttonSize / 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF25D366).withValues(alpha: _isDragging ? 0.6 : 0.4),
                      blurRadius: _isDragging ? 16 : 10,
                      spreadRadius: _isDragging ? 2 : 1,
                      offset: const Offset(0, 4),
                    ),
                    const BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // أيقونة الواتساب المفردة
                    Icon(
                      Icons.chat_bubble_rounded,
                      color: Colors.white,
                      size: _isDockedEdge ? 20 : 28,
                    ),

                    // نقطة الاتصال الخضراء النابضة (Online indicator)
                    if (!_isDockedEdge)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB9F6CA),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFF69F0AE),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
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
}
