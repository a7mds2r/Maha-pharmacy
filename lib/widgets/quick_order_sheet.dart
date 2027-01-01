import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_colors.dart';
import '../models/cart_item.dart';
import '../models/medicine.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../state/app_state.dart';
import '../state/order_state.dart';

class QuickOrderSheet extends StatefulWidget {
  final VoidCallback? onClose;

  const QuickOrderSheet({super.key, this.onClose});

  @override
  State<QuickOrderSheet> createState() => _QuickOrderSheetState();
}

class _QuickOrderSheetState extends State<QuickOrderSheet> {
  String _fulfillmentType = 'home'; // 'home' or 'pickup'
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  final List<File> _selectedImages = [];
  final List<String> _attachedFileNames = [];
  final List<String> _attachedFileSizes = [];
  final FocusNode _notesFocusNode = FocusNode();
  final GlobalKey _notesKey = GlobalKey();
  bool _isLocating = false;
  bool _isLocationShared = false;
  bool _isSubmitting = false;
  String? _gpsCoordinates;
  bool _lastHasNotes = false;

  @override
  void initState() {
    super.initState();
    _notesController.addListener(_onNotesChanged);
    _notesFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_notesFocusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted && _notesKey.currentContext != null) {
          Scrollable.ensureVisible(
            _notesKey.currentContext!,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            alignment: 0.2,
          );
        }
      });
    }
  }

  void _onNotesChanged() {
    final has = _notesController.text.trim().isNotEmpty;
    if (has != _lastHasNotes) {
      _lastHasNotes = has;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _notesController.removeListener(_onNotesChanged);
    _notesFocusNode.removeListener(_onFocusChanged);
    _notesFocusNode.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickPrescriptionImage(ImageSource source, bool isArabic) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (picked == null) return;

      final file = File(picked.path);
      final bytes = await file.length();
      final mb = (bytes / (1024 * 1024)).toStringAsFixed(1);

      setState(() {
        _selectedImages.add(file);
        _attachedFileNames.add(picked.name);
        _attachedFileSizes.add('$mb MB');
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF105B45),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF4EE1A0),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic
                      ? 'تم إرفاق صورة (${_selectedImages.length}): ${picked.name} (روشتة / علبة دواء)'
                      : 'Image (${_selectedImages.length}) attached: ${picked.name}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error picking prescription image: $e');
    }
  }

  Future<void> _shareCurrentLocation(bool isArabic) async {
    setState(() {
      _isLocating = true;
    });

    // The device's real position, or an honest failure. The old 900 ms wait
    // invented a coordinate, which the pharmacist would have trusted.
    final pos = await OrderService.determinePosition();
    if (!mounted) return;

    if (pos == null) {
      setState(() => _isLocating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            isArabic
                ? 'مش قادرين نقرأ موقعك. اكتب العنوان بالتفصيل أو جرّب تاني.'
                : 'We could not read your location. Type the address or try again.',
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLocating = false;
      _isLocationShared = true;
      _gpsCoordinates =
          '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
      _addressController.text = isArabic
          ? 'قرية بساط كريم الدين - موقع GPS مباشر: $_gpsCoordinates'
          : 'Besat Karim El-Din Village - Live GPS: $_gpsCoordinates';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF105B45),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF4EE1A0),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic
                    ? 'تم قراءة موقعك من الجهاز ومشاركته مع الصيدلية'
                    : 'Your location was read from the device and shared',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitQuickOrder(BuildContext context, bool isArabic) async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final hasNotes = _notesController.text.trim().isNotEmpty;
    final hasPrescription = _selectedImages.isNotEmpty;

    // Validation
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(isArabic
              ? 'يرجى كتابة اسم المريض بالكامل'
              : 'Please enter patient name'),
        ),
      );
      return;
    }

    if (phone.isEmpty || phone.length < 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(isArabic
              ? 'يرجى إدخال رقم هاتف صحيح للتواصل (11 رقم)'
              : 'Please enter a valid phone number'),
        ),
      );
      return;
    }

    if (_fulfillmentType == 'home' && address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(isArabic
              ? 'يرجى كتابة العنوان أو مشاركة موقعك للتوصيل'
              : 'Please enter delivery address or share location'),
        ),
      );
      return;
    }

    // Must have either medication name or attached prescription
    if (!hasNotes && !hasPrescription) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(isArabic
              ? 'يرجى كتابة اسم الدواء أو تصوير الروشتة للمتابعة'
              : 'Please enter medication name or attach prescription'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final orderState = Provider.of<OrderState>(context, listen: false);

    final fullAddress = _fulfillmentType == 'home'
        ? (() {
            var addr = address.trim();
            if (!addr.contains('بساط كريم الدين') &&
                !addr.contains('Besat Karim El-Din')) {
              addr = isArabic
                  ? 'قرية بساط كريم الدين: $addr'
                  : 'Besat Karim El-Din Village: $addr';
            }
            if (_isLocationShared &&
                _gpsCoordinates != null &&
                !addr.contains(_gpsCoordinates!)) {
              addr = '$addr [GPS: $_gpsCoordinates]';
            }
            return addr;
          })()
        : (isArabic
            ? 'استلام من صيدلية د. مها - بساط كريم الدين'
            : 'Store Pickup: Dr. Maha Pharmacy - Besat Karim El-Din');

    final medDescription = hasNotes
        ? _notesController.text.trim()
        : (isArabic
            ? 'طلب روشتة طبية مرفقة - فحص وصرف دوائي'
            : 'Prescription attached - Dispensing request');

    final quickItem = CartItem(
      medicine: Medicine(
        id: 'quick_${DateTime.now().millisecondsSinceEpoch}',
        nameAr: medDescription,
        nameEn: medDescription,
        moleculeAr: 'استشارة وصرف دواء',
        moleculeEn: 'Clinical Consultation & Dispensing',
        dosage: 'حسب وصف الصيدلي',
        packInfoAr: 'عبوة أصلية',
        packInfoEn: 'Standard Pack',
        manufacturer: 'صيدلية د. مها - بساط كريم الدين',
        categorySlug: 'chronic',
        price: 0.0,
        isRxRequired: hasPrescription,
        isChronic: false,
        imageUrl: '',
        descriptionAr: 'طلب مباشر من شاشة اطلب دوائك',
        descriptionEn: 'Quick order direct submission',
        dosageUsageAr: 'حسب إرشادات الصيدلي',
        dosageUsageEn: 'As advised by the pharmacist',
        precautionsAr: 'يرجى مراجعة الصيدلي',
        precautionsEn: 'Consult pharmacist upon delivery',
      ),
      quantity: 1,
    );

    final hasImages = _selectedImages.isNotEmpty;
    final imagesToUpload = List<File>.from(_selectedImages);

    // 1. Instant Unique Order Number & ID (Local Confirmation within milliseconds!)
    final instantOrderNumber =
        'MH-${(DateTime.now().millisecondsSinceEpoch % 900000 + 100000)}';
    final instantOrderId =
        'ord-${DateTime.now().millisecondsSinceEpoch}';

    // 2. Create the customized order in OrderState IMMEDIATELY
    final newOrder = PharmacyOrder(
      id: instantOrderId,
      orderNumber: instantOrderNumber,
      items: [quickItem],
      subtotal: 0.0,
      deliveryFee: _fulfillmentType == 'home' ? 15.0 : 0.0,
      total: _fulfillmentType == 'home' ? 15.0 : 0.0,
      patientName: name,
      patientPhone: phone,
      deliveryAddress: fullAddress,
      fulfillmentType: _fulfillmentType,
      paymentMethod: 'cash',
      createdAt: DateTime.now(),
      estimatedArrivalAr: _fulfillmentType == 'home'
          ? 'الوصول المتوقع: 25 دقيقة'
          : 'جاهز خلال 15 دقيقة',
      estimatedArrivalEn: _fulfillmentType == 'home'
          ? 'Est. Arrival: 25 mins'
          : 'Ready in 15 mins',
      currentStageIndex: 1, // Under Pharmacist review
      stages: PharmacyOrder.default8Stages(activeIndex: 1),
      internalPharmacistNotes:
          _notesController.text.isNotEmpty ? _notesController.text : null,
      prescriptionImageUrl:
          _selectedImages.isNotEmpty ? _selectedImages.first.path : null,
    );

    // 3. Submit first; the order enters the app only when the server took it.
    final submitted = await _dispatchBackgroundSubmission(
      orderState: orderState,
      name: name,
      phone: phone,
      fulfillmentType: _fulfillmentType,
      fullAddress: fullAddress,
      medDescription: medDescription,
      quickItem: quickItem,
      hasImages: hasImages,
      imagesToUpload: imagesToUpload,
      localOrder: newOrder,
    );

    if (!mounted) return;
    if (!submitted) {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Text(
            isArabic
                ? 'لم يتم إرسال طلبك. لم يصل للصيدلية. جرّب تاني.'
                : 'Your order was not sent. The pharmacy did not receive it. Please try again.',
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
          ),
          action: SnackBarAction(
            label: isArabic ? 'إعادة المحاولة' : 'Retry',
            textColor: const Color(0xFFFFD9D9),
            onPressed: () => _submitQuickOrder(context, isArabic),
          ),
        ),
      );
      return;
    }

    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted || !context.mounted) return;
    setState(() => _isSubmitting = false);

    // Close the Quick Order Sheet
    if (widget.onClose != null) widget.onClose!();

    // Show floating confirmation SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF105B45),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFF4EE1A0), size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic
                    ? 'تم تأكيد طلبك #$instantOrderNumber، جاري التجهيز والتوصيل لباب منزلك'
                    : 'Order #$instantOrderNumber confirmed, preparing for home delivery',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Automatically navigate immediately to Tab 3 (التتبع) to show the live order tracker!
    Provider.of<AppState>(context, listen: false).setTab(3);
  }

  Future<bool> _dispatchBackgroundSubmission({
    required OrderState orderState,
    required String name,
    required String phone,
    required String fulfillmentType,
    required String fullAddress,
    required String medDescription,
    required CartItem quickItem,
    required bool hasImages,
    required List<File> imagesToUpload,
    required PharmacyOrder localOrder,
  }) async {
    try {
      final result = await OrderService.submitOrder(
        customerName: name,
        customerPhone: phone,
        orderType: fulfillmentType == 'home' ? 'delivery' : 'pickup',
        deliveryAddress: fullAddress,
        customerNotes: medDescription,
        items: [quickItem],
        idempotencyKey:
            'quick_${localOrder.createdAt.millisecondsSinceEpoch}_$phone',
        hasPrescription: hasImages,
      );

      if (result.success && result.orderId != null) {
        orderState.placeNewOrder(localOrder);
        orderState.attachServerOrder(
          localOrderId: localOrder.id,
          serverOrderId: result.orderId!,
          serverOrderNumber: result.orderNumber ?? localOrder.orderNumber,
        );
      }

      if (result.success && result.orderId != null && hasImages && imagesToUpload.isNotEmpty) {
        try {
          await OrderService.uploadPrescriptionImages(
            orderId: result.orderId!,
            orderNumber: result.orderNumber!,
            phone: phone,
            imageFiles: imagesToUpload,
          );
        } catch (uploadErr) {
          debugPrint('Background prescription upload exception: $uploadErr');
          await OrderService.requestOrderAlert(
            orderNumber: result.orderNumber!,
            phone: phone,
          );
        }
      }
      return result.success && result.orderId != null;
    } catch (e) {
      debugPrint('Background order submission error: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<AppState>().isArabic;
    final hasPrescription = _selectedImages.isNotEmpty;
    final hasNotes = _notesController.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.secondaryContainer,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F004230),
            blurRadius: 18,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drawer Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.edit_note_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('quick_order_title'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (widget.onClose != null)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  color: AppColors.onSurfaceVariant,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: widget.onClose,
                ),
            ],
          ),
          const Divider(height: 20),

          // 1. Patient Name Block
          Row(
            children: [
              const Icon(Icons.person_rounded,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                context.tr('patient_name_input_label'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isArabic ? '(مطلوب)' : '(Required)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          TextField(
            controller: _nameController,
            style: const TextStyle(
              color: Color(0xFF17231E),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.badge_outlined,
                  size: 20, color: AppColors.primary),
              hintText: context.tr('patient_name_input_hint'),
              hintStyle: const TextStyle(
                color: Color(0xFF88968E),
                fontSize: 13,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFD1DCD6), width: 1.2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFD1DCD6), width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Phone Number Block
          Row(
            children: [
              const Icon(Icons.phone_rounded,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                context.tr('patient_phone_input_label'),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isArabic ? '(مطلوب)' : '(Required)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(
              color: Color(0xFF17231E),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.phone_iphone_rounded,
                  size: 20, color: AppColors.primary),
              hintText: isArabic
                  ? 'رقم الهاتف للتواصل (11 رقمًا)'
                  : context.tr('patient_phone_input_hint'),
              hintStyle: const TextStyle(
                color: Color(0xFF88968E),
                fontSize: 13,
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFD1DCD6), width: 1.2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFD1DCD6), width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 2. Fulfillment Method Toggle (Home vs Store)
          Row(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                context.tr('fulfillment_type'),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              // Home Delivery
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _fulfillmentType = 'home'),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _fulfillmentType == 'home'
                          ? AppColors.secondaryContainer.withValues(alpha: 0.45)
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _fulfillmentType == 'home'
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                        width: _fulfillmentType == 'home' ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                context.tr('home_delivery'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (_fulfillmentType == 'home')
                              const CircleAvatar(
                                radius: 4,
                                backgroundColor: AppColors.primary,
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          context.tr('home_delivery_desc'),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Store Pickup
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _fulfillmentType = 'pickup'),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _fulfillmentType == 'pickup'
                          ? AppColors.secondaryContainer.withValues(alpha: 0.45)
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _fulfillmentType == 'pickup'
                            ? AppColors.primary
                            : AppColors.outlineVariant,
                        width: _fulfillmentType == 'pickup' ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                context.tr('store_pickup'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.tertiaryFixed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                context.tr('free_tag'),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onTertiaryFixed,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          context.tr('store_pickup_desc'),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 3. Home Delivery Address Field + Share Location Action
          if (_fulfillmentType == 'home') ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isArabic
                            ? 'عنوان التوصيل في قرية بساط كريم الدين:'
                            : 'Delivery Address in Besat Karim El-Din:',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Share Location Button
                    InkWell(
                      onTap: _isLocating
                          ? null
                          : () => _shareCurrentLocation(isArabic),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer
                              .withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isLocating)
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppColors.primary),
                              )
                            else
                              const Icon(
                                Icons.share_location_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            const SizedBox(width: 4),
                            Text(
                              _isLocating
                                  ? context.tr('locating_gps')
                                  : context.tr('share_location_btn'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _addressController,
                  style: const TextStyle(
                    color: Color(0xFF17231E),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    hintText: context.tr('delivery_address_hint'),
                    hintStyle: const TextStyle(
                      color: Color(0xFF6B7770),
                      fontSize: 13,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                if (_isLocationShared) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color:
                          AppColors.secondaryContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.secondary),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.primary, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            (isArabic ? 'تم قراءة موقعك من الجهاز' : 'Your location was read from the device'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.outlineVariant),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.tr('branch_pickup_info'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),

          // 4. Medicine Name / Manual Entry
          Row(
            children: [
              const Icon(Icons.medication_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'كتابة اسم الدواء يدوياً:' : 'Enter Medication Name:',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                hasPrescription
                    ? (isArabic ? '(اختياري)' : '(Optional)')
                    : (isArabic ? '(مطلوب إن لم ترفق روشتة)' : '(Required if no photo)'),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: hasPrescription
                      ? AppColors.outline
                      : (!hasNotes ? AppColors.error : AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Quick Medication Suggestions Chips (اختيار سريع للأدوية الشائعة)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                'بنادول إكسترا',
                'كونكور 5 مجم',
                'أوجمنتين 1 جم',
                'كتافلام 50',
                'أوميجا 3',
                'فيتامين سي',
                'بنادول كولد',
              ].map((medName) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ActionChip(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    avatar: const Icon(Icons.add_circle_outline_rounded,
                        size: 14, color: AppColors.primary),
                    label: Text(medName),
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                    backgroundColor:
                        AppColors.secondaryContainer.withValues(alpha: 0.6),
                    side: BorderSide(
                      color: AppColors.primary.withValues(alpha: 0.25),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    onPressed: () {
                      final current = _notesController.text.trim();
                      if (current.isEmpty) {
                        _notesController.text = medName;
                      } else if (!current.contains(medName)) {
                        _notesController.text = '$current + $medName';
                      }
                      _notesController.selection = TextSelection.fromPosition(
                        TextPosition(offset: _notesController.text.length),
                      );
                      _notesFocusNode.requestFocus();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),

          Container(
            key: _notesKey,
            child: TextField(
              controller: _notesController,
              focusNode: _notesFocusNode,
              maxLines: 2,
              scrollPadding: const EdgeInsets.only(bottom: 220),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(
                color: Color(0xFF17231E),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                hintText: isArabic
                    ? 'اكتب اسم الدواء، التركيز أو أي ملاحظات طبية...'
                    : context.tr('medicine_notes_hint'),
                hintStyle: const TextStyle(
                  color: Color(0xFF6B7770),
                  fontSize: 13,
                ),
                contentPadding: const EdgeInsets.all(12),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: _notesController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            size: 18, color: AppColors.outline),
                        onPressed: () {
                          _notesController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // 5. Prescription Photo Upload (Integrated with Camera & Gallery)
          Row(
            children: [
              const Icon(Icons.document_scanner_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                isArabic ? 'إرفاق صورة (روشتة أو علبة دواء):' : 'Attach Photo (Rx / Medicine Box):',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                hasNotes
                    ? (isArabic ? '(اختياري)' : '(Optional)')
                    : (isArabic ? '(مطلوب إن لم تكتب الدواء)' : '(Required if no text)'),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: hasNotes
                      ? AppColors.outline
                      : (!hasPrescription ? AppColors.error : AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            isArabic
                ? 'يمكنك تصوير علبة الدواء القديمة أو شريط العلاج مباشرة بكاميرا الموبايل'
                : 'You can snap your old medicine box or blister pack directly',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),

          if (_selectedImages.isNotEmpty) ...[
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _selectedImages.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final file = _selectedImages[index];
                final fileName = _attachedFileNames.length > index ? _attachedFileNames[index] : 'Photo_${index + 1}.jpg';
                final fileSize = _attachedFileSizes.length > index ? _attachedFileSizes[index] : '';

                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          file,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isArabic
                                  ? 'صورة ${index + 1}: $fileName'
                                  : 'Photo ${index + 1}: $fileName',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$fileSize • ${isArabic ? "مرفقة وجاهزة للإرسال للبوت" : "Ready to send to Telegram"}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel_rounded, color: AppColors.error, size: 22),
                        tooltip: isArabic ? 'إلغاء هذه الصورة' : 'Remove this Image',
                        onPressed: () {
                          setState(() {
                            _selectedImages.removeAt(index);
                            if (_attachedFileNames.length > index) _attachedFileNames.removeAt(index);
                            if (_attachedFileSizes.length > index) _attachedFileSizes.removeAt(index);
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                isArabic
                    ? 'أضف صورة أخرى (مثلاً روشتة + علبة دواء للطلب نفسه):'
                    : 'Add another photo (e.g. prescription + medicine box):',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(42),
                    side: const BorderSide(
                      color: AppColors.outlineVariant,
                      width: 1.2,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _pickPrescriptionImage(ImageSource.camera, isArabic),
                  icon: const Icon(
                    Icons.camera_alt_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    isArabic
                        ? (_selectedImages.isEmpty ? 'تصوير بالكاميرا' : 'صورة أخرى بالكاميرا')
                        : (_selectedImages.isEmpty ? 'Take Photo' : 'Another Photo'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(42),
                    side: const BorderSide(
                      color: AppColors.outlineVariant,
                      width: 1.2,
                    ),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => _pickPrescriptionImage(ImageSource.gallery, isArabic),
                  icon: const Icon(
                    Icons.photo_library_rounded,
                    size: 18,
                    color: AppColors.secondary,
                  ),
                  label: Text(
                    isArabic
                        ? (_selectedImages.isEmpty ? 'من الاستوديو' : 'صورة أخرى من الاستوديو')
                        : (_selectedImages.isEmpty ? 'From Gallery' : 'Another From Gallery'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 6. Submit Button (Full Width, Crisp white text)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandMagenta,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isSubmitting
                  ? null
                  : () => _submitQuickOrder(context, isArabic),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('send_to_pharmacist'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
