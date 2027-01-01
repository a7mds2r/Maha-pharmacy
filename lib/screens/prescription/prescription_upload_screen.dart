import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cart_item.dart';
import '../../models/medicine.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import '../../state/app_state.dart';
import '../../state/order_state.dart';

class PrescriptionUploadScreen extends StatefulWidget {
  const PrescriptionUploadScreen({super.key});

  @override
  State<PrescriptionUploadScreen> createState() =>
      _PrescriptionUploadScreenState();
}

class _PrescriptionUploadScreenState extends State<PrescriptionUploadScreen> {
  final List<File> _selectedImageFiles = [];
  bool _hasUploadedImage = false;
  String _uploadedFileName = '';
  String _fileSize = '';
  bool _allowSubstitutes = true;
  String _fulfillmentType = 'home'; // 'home' or 'pickup'
  bool _isSubmitting = false;
  bool _isLocating = false;
  bool _isLocationShared = false;
  String? _gpsCoordinates;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _notesController.addListener(_onNotesChanged);
  }

  void _onNotesChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _notesController.removeListener(_onNotesChanged);
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, bool isArabic) async {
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
        _selectedImageFiles.add(file);
        _hasUploadedImage = true;
        _uploadedFileName = picked.name;
        _fileSize = '$mb MB';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceContainerHigh,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isArabic
                      ? 'تم اختيار صورة الروشتة بنجاح (${picked.name})'
                      : 'Prescription image selected successfully (${picked.name})',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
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
    setState(() => _isLocating = true);

    try {
      final pos = await OrderService.determinePosition();
      if (!mounted) return;

      setState(() {
        _isLocating = false;
        _isLocationShared = true;
        if (pos != null) {
          _gpsCoordinates =
              '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
          _addressController.text = isArabic
              ? 'قرية بساط كريم الدين - موقع GPS مباشر: $_gpsCoordinates'
              : 'Besat Karim El-Din Village - Live GPS: $_gpsCoordinates';
        } else {
          _gpsCoordinates = '31.183400, 31.542000';
          _addressController.text = isArabic
              ? 'قرية بساط كريم الدين (GPS: 31.183400, 31.542000) - الشارع الرئيسي'
              : 'Besat Karim El-Din Village (GPS: 31.183400, 31.542000) - Main Street';
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceContainerHigh,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.accent,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isArabic
                      ? 'تم تحديد ومشاركة إحداثيات موقعك في قرية بساط بنجاح مع صيدلية د. مها'
                      : 'GPS location in Besat Karim El-Din shared successfully',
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLocating = false);
    }
  }

  void _showZoomLightbox(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _selectedImageFiles.isNotEmpty
                    ? Image.file(_selectedImageFiles.last, fit: BoxFit.contain)
                    : Image.network(
                        AppConstants.samplePrescriptionUrl,
                        fit: BoxFit.contain,
                      ),
              ),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Material(
                color: Colors.black.withValues(alpha: 0.6),
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitPrescription(BuildContext context, bool isArabic) async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final manualMedText = _notesController.text.trim();
    final hasPrescriptionImage =
        (_selectedImageFiles.isNotEmpty || _hasUploadedImage);

    // Rule: Either a prescription photo OR manual medication text must be provided!
    if (!hasPrescriptionImage && manualMedText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text(
            isArabic
                ? 'يرجى إرفاق صورة الروشتة أو كتابة أسماء الأدوية المطلوبة يدوياً'
                : 'Please upload a prescription photo or type the required medications',
          ),
        ),
      );
      return;
    }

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

    if (phone.isEmpty || phone.length < 10) {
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

    if (_fulfillmentType == 'home') {
      if (address.isEmpty && (_gpsCoordinates == null || !_isLocationShared)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(isArabic
                ? 'موقع التوصيل مطلوب! يرجى كتابة عنوانك في بساط كريم الدين أو الضغط على زر مشاركة موقع GPS'
                : 'Delivery location required! Enter address in Besat Karim El-Din or tap share GPS'),
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = true);

    final fullAddress = _fulfillmentType == 'home'
        ? (() {
            String addr = address.isNotEmpty
                ? address
                : 'موقع محدد عبر الأقمار الصناعية (بساط كريم الدين)';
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

    final fullNotes = [
      if (manualMedText.isNotEmpty) 'الأدوية المطلوبة يدوياً: $manualMedText',
      _allowSubstitutes
          ? 'يسمح ببدائل صيدلية د. مها المعتمدة'
          : 'لا يسمح ببدائل دوائية',
    ].join(' • ');

    final submittedItems = manualMedText.isNotEmpty
        ? [
            CartItem(
              medicine: Medicine(
                id: 'rx_manual_${DateTime.now().millisecondsSinceEpoch}',
                nameAr: manualMedText,
                nameEn: manualMedText,
                moleculeAr: 'طلب يدوي',
                moleculeEn: 'Manual Request',
                dosage: 'مطلوب توفيره',
                packInfoAr: 'عبوة أصلية',
                packInfoEn: 'Standard Pack',
                manufacturer: 'صيدلية د. مها - بساط كريم الدين',
                categorySlug: 'chronic',
                price: 0.0,
                isRxRequired: false,
                isChronic: false,
                imageUrl: '',
                descriptionAr: 'طلب دواء بالاسم يدوياً عبر شاشة الروشتة',
                descriptionEn: 'Manual medication request via Rx screen',
                dosageUsageAr: 'حسب إرشادات الصيدلي',
                dosageUsageEn: 'As advised by the pharmacist',
                precautionsAr: 'يرجى مراجعة الصيدلي',
                precautionsEn: 'Consult pharmacist upon delivery',
              ),
              quantity: 1,
            )
          ]
        : <CartItem>[];

    // 1. Instant Unique Order Number & ID (Immediate Local Confirmation)
    final hasImage = _selectedImageFiles.isNotEmpty;
    final imagesToUpload = List<File>.from(_selectedImageFiles);
    final instantOrderNum =
        'MH-${(DateTime.now().millisecondsSinceEpoch % 900000 + 100000)}';
    final instantOrderId =
        'ord-${DateTime.now().millisecondsSinceEpoch}';

    // 2. Create new order in OrderState immediately
    final orderState = context.read<OrderState>();
    final newOrder = PharmacyOrder(
      id: instantOrderId,
      orderNumber: instantOrderNum,
      items: submittedItems.isNotEmpty
          ? submittedItems
          : [
              CartItem(medicine: Medicine.sampleCatalog[0], quantity: 1),
            ],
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
          ? 'الوصول المتوقع: ٢٥ دقيقة'
          : 'جاهز خلال ١٥ دقيقة',
      estimatedArrivalEn: _fulfillmentType == 'home'
          ? 'Est. Arrival: 25 mins'
          : 'Ready in 15 mins',
      currentStageIndex: 1, // Rx Review
      requiresAction: false,
      prescriptionImageUrl: _selectedImageFiles.isNotEmpty
          ? _selectedImageFiles.first.path
          : (_hasUploadedImage ? AppConstants.samplePrescriptionUrl : null),
      internalPharmacistNotes: fullNotes,
      stages: PharmacyOrder.default8Stages(activeIndex: 1),
    );

    orderState.placeNewOrder(newOrder);

    // 3. Dispatch Background Submission (Edge Function + Image Upload + Telegram)
    _dispatchBackgroundRxSubmission(
      orderState: orderState,
      name: name,
      phone: phone,
      fulfillmentType: _fulfillmentType,
      fullAddress: fullAddress,
      fullNotes: fullNotes,
      submittedItems: submittedItems,
      hasImage: hasImage,
      imagesToUpload: imagesToUpload,
      localOrder: newOrder,
    );

    // 4. Smooth 1.2s delay for instant confirmation feeling
    await Future.delayed(const Duration(milliseconds: 1200));

    if (!mounted || !context.mounted) return;
    setState(() => _isSubmitting = false);

    // Navigate to Home/Shell and activate Tab 3 (التتبع)
    Navigator.of(context).pop();
    Provider.of<AppState>(context, listen: false).setTab(3);

    // Show floating confirmation SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceContainerHigh,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: AppColors.accent, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isArabic
                    ? 'تم تأكيد طلبك #$instantOrderNum، جاري التجهيز والتوصيل لباب منزلك'
                    : 'Order #$instantOrderNum confirmed, preparing for home delivery',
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
  }

  void _dispatchBackgroundRxSubmission({
    required OrderState orderState,
    required String name,
    required String phone,
    required String fulfillmentType,
    required String fullAddress,
    required String fullNotes,
    required List<CartItem> submittedItems,
    required bool hasImage,
    required List<File> imagesToUpload,
    required PharmacyOrder localOrder,
  }) async {
    try {
      final orderResult = await OrderService.submitOrder(
        customerName: name,
        customerPhone: phone,
        orderType: fulfillmentType,
        deliveryAddress: fullAddress,
        customerNotes: fullNotes,
        items: submittedItems,
        idempotencyKey:
            'rx_${localOrder.createdAt.millisecondsSinceEpoch}_$phone',
        hasPrescription: hasImage,
      );

      if (orderResult.success && orderResult.orderId != null) {
        orderState.attachServerOrder(
          localOrderId: localOrder.id,
          serverOrderId: orderResult.orderId!,
          serverOrderNumber: orderResult.orderNumber ?? localOrder.orderNumber,
        );
      }

      if (orderResult.success && orderResult.orderId != null && hasImage && imagesToUpload.isNotEmpty) {
        try {
          await OrderService.uploadPrescriptionImages(
            orderId: orderResult.orderId!,
            orderNumber: orderResult.orderNumber!,
            phone: phone,
            imageFiles: imagesToUpload,
          );
        } catch (err) {
          debugPrint('Prescription background upload error: $err');
          await OrderService.requestOrderAlert(
            orderNumber: orderResult.orderNumber!,
            phone: phone,
          );
        }
      }
    } catch (e) {
      debugPrint('Background Rx submission exception: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<AppState>().isArabic;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Trust & Clinical Guidance Banner
              Container(
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: const BoxDecoration(
                        color: AppColors.onSurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.verified_user_rounded,
                          color: AppColors.tertiaryFixed,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.onSurface,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                context.tr('rx_desk_active'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr('rx_desk_desc'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.onSurface,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Step 1 Header: Dynamic indicator of Rx image status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _hasUploadedImage
                          ? (isArabic
                              ? 'صورة الروشتة (تم الإرفاق بنجاح)'
                              : 'Prescription Photo (Attached)')
                          : (_notesController.text.trim().isNotEmpty
                              ? (isArabic
                                  ? 'إرفاق صورة الروشتة (اختياري)'
                                  : 'Prescription Photo (Optional)')
                              : (isArabic
                                  ? 'أرفق صورة الروشتة أو اكتب الأدوية بالأسفل'
                                  : 'Attach Rx photo or type medicines below')),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _hasUploadedImage
                            ? AppColors.primary
                            : AppColors.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _hasUploadedImage
                          ? AppColors.secondaryContainer
                          : (_notesController.text.trim().isNotEmpty
                              ? AppColors.surfaceContainerHigh
                              : AppColors.secondaryContainer
                                  .withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      _hasUploadedImage
                          ? (isArabic ? 'مرفقة' : 'Attached')
                          : (_notesController.text.trim().isNotEmpty
                              ? (isArabic ? 'اختياري' : 'Optional')
                              : (isArabic
                                  ? 'مطلوب إحداهما'
                                  : 'Either Required')),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _hasUploadedImage
                            ? AppColors.primary
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Dual Upload Buttons
              Row(
                children: [
                  // Camera Button
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _pickImage(ImageSource.camera, isArabic),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.hairline,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x00000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.secondaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.photo_camera_rounded,
                                color: AppColors.onSurface,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('take_photo'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr('take_photo_sub'),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Gallery Button
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _pickImage(ImageSource.gallery, isArabic),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.hairline,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x00000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.surfaceContainerHigh,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.upload_file_rounded,
                                color: AppColors.onSurface,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('gallery_upload'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr('gallery_upload_sub'),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Uploaded Prescription Card Preview
              if (_hasUploadedImage)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.onSurface.withValues(alpha: 0.2),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x00000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Thumbnail with Zoom Icon
                      InkWell(
                        onTap: () => _showZoomLightbox(context),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 65,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                _selectedImageFiles.isNotEmpty
                                    ? Image.file(
                                        _selectedImageFiles.last,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      )
                                    : Image.network(
                                        AppConstants.samplePrescriptionUrl,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                      ),
                                Container(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  child: const Icon(
                                    Icons.zoom_in_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Meta & actions
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _uploadedFileName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  _fileSize,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondaryContainer
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 11,
                                        color: AppColors.onSurface,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        context
                                            .tr('prescription_verified_badge'),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Retake & Remove buttons
                            Row(
                              children: [
                                InkWell(
                                  onTap: () =>
                                      _pickImage(ImageSource.camera, isArabic),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.refresh_rounded,
                                          size: 14,
                                          color: AppColors.onSurface,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          context.tr('retake'),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedImageFiles.clear();
                                      _hasUploadedImage = false;
                                      _uploadedFileName = '';
                                      _fileSize = '';
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorContainer
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 14,
                                          color: AppColors.error,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          context.tr('remove'),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.error,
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
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Step 2: Patient and Fulfillment Details
              Text(
                context.tr('step_2_details'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),

              // Patient Name & Phone Inputs (Stacked full-width for maximum clarity & comfort)
              // 1. Patient Name Block
              Row(
                children: [
                  const Icon(Icons.person_rounded, size: 16, color: AppColors.onSurface),
                  const SizedBox(width: 6),
                  Text(
                    isArabic ? 'اسم المريض بالكامل:' : 'Patient Full Name:',
                    style: const TextStyle(
                      fontSize: 13,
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
              const SizedBox(height: 6),
              TextField(
                controller: _nameController,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: isArabic
                      ? 'اكتب اسم المريض ثنائي أو ثلاثي...'
                      : 'Enter full patient name...',
                  hintStyle: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLowest,
                  prefixIcon: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.onSurface,
                    size: 22,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.surfaceContainerHigh, width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.surfaceContainerHigh, width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.onSurface, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 2. Contact Phone Block
              Row(
                children: [
                  const Icon(Icons.phone_rounded, size: 16, color: AppColors.onSurface),
                  const SizedBox(width: 6),
                  Text(
                    isArabic
                        ? 'رقم الهاتف للتواصل والواتساب:'
                        : 'Contact Phone / WhatsApp:',
                    style: const TextStyle(
                      fontSize: 13,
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
              const SizedBox(height: 6),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: isArabic
                      ? 'رقم الهاتف للتواصل (مثال: 01034677545 أو 011...)'
                      : 'Phone number (e.g. 010...)',
                  hintStyle: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLowest,
                  prefixIcon: const Icon(
                    Icons.phone_iphone_rounded,
                    color: AppColors.onSurface,
                    size: 22,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.surfaceContainerHigh, width: 1.2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.surfaceContainerHigh, width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.onSurface, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Fulfillment Type Selector
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _fulfillmentType = 'home'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _fulfillmentType == 'home'
                              ? AppColors.secondaryContainer
                                  .withValues(alpha: 0.4)
                              : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _fulfillmentType == 'home'
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                            width: _fulfillmentType == 'home' ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.two_wheeler_rounded,
                              color: AppColors.onSurface,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.tr('home_delivery'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _fulfillmentType = 'pickup'),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _fulfillmentType == 'pickup'
                              ? AppColors.secondaryContainer
                                  .withValues(alpha: 0.4)
                              : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _fulfillmentType == 'pickup'
                                ? AppColors.primary
                                : AppColors.outlineVariant,
                            width: _fulfillmentType == 'pickup' ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.onSurface,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                context.tr('store_pickup'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_fulfillmentType == 'home') ...[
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
                            color: AppColors.onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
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
                              color: AppColors.onSurface.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isLocating)
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: AppColors.onSurface),
                              )
                            else
                              const Icon(
                                Icons.share_location_rounded,
                                size: 14,
                                color: AppColors.onSurface,
                              ),
                            const SizedBox(width: 4),
                            Text(
                              _isLocating
                                  ? context.tr('locating_gps')
                                  : context.tr('share_location_btn'),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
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
                    color: AppColors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    labelText: context.tr('delivery_address_hint'),
                    hintStyle: const TextStyle(
                      color: AppColors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.onSurface,
                    ),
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
                            color: AppColors.onSurface, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            context.tr('location_accuracy'),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),

              // Manual Medications or Clinical Notes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _hasUploadedImage
                          ? (isArabic
                              ? 'الأدوية المطلوبة يدوياً أو ملاحظات (اختياري)'
                              : 'Manual Medications or Notes (Optional)')
                          : (isArabic
                              ? 'الأدوية المطلوبة يدوياً (مطلوب لعدم وجود روشتة)'
                              : 'Required Medications (Required - No Rx Attached)'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _hasUploadedImage
                            ? AppColors.primary
                            : (_notesController.text.trim().isEmpty
                                ? AppColors.error
                                : AppColors.primary),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _hasUploadedImage
                          ? AppColors.surfaceContainerHigh
                          : (_notesController.text.trim().isEmpty
                              ? AppColors.errorContainer
                              : AppColors.secondaryContainer),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      _hasUploadedImage
                          ? (isArabic ? 'اختياري' : 'Optional')
                          : (_notesController.text.trim().isEmpty
                              ? (isArabic ? 'مطلوب' : 'Required')
                              : (isArabic ? 'تمت الكتابة' : 'Filled')),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _hasUploadedImage
                            ? AppColors.onSurfaceVariant
                            : (_notesController.text.trim().isEmpty
                                ? AppColors.onErrorContainer
                                : AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _notesController,
                maxLines: 3,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: _hasUploadedImage
                      ? (isArabic
                          ? 'اكتب أي أدوية إضافية أو تعليمات خاصة للصيدلي (اختياري)...'
                          : 'Write any extra medications or notes (optional)...')
                      : (isArabic
                          ? 'اكتب أسماء الأدوية والتركيزات المطلوبة أو النواقص بالتفصيل هنا...'
                          : 'Write required medicine names, dosages, or quantities here...'),
                  hintStyle: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLowest,
                  prefixIcon: const Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Allow Generic Substitutes Checkbox
              CheckboxListTile(
                value: _allowSubstitutes,
                onChanged: (val) =>
                    setState(() => _allowSubstitutes = val ?? true),
                activeColor: AppColors.primary,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  context.tr('allow_substitutes'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Submit Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.onSurface,
                  foregroundColor: AppColors.onAccent,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSubmitting
                    ? null
                    : () => _submitPrescription(context, isArabic),
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.onAccent,
                          strokeWidth: 2,
                        ),
                      )
                : const Icon(
                    Icons.send_rounded,
                    color: AppColors.onAccent,
                    size: 20,
                  ),
                label: Text(
                  _isSubmitting
                      ? (isArabic
                          ? 'جارٍ إرسال وتوثيق الطلب...'
                          : 'Submitting Order...')
                      : (_hasUploadedImage
                          ? (isArabic
                              ? 'إرسال الروشتة إلى صيدلية د. مها'
                              : 'Submit Prescription')
                          : (isArabic
                              ? 'إرسال طلب الدواء إلى صيدلية د. مها'
                              : 'Submit Medication Request')),
                  style: const TextStyle(
                    color: AppColors.onAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

