import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/cart_item.dart';
import '../../models/order.dart';
import '../../services/order_service.dart';
import '../../state/app_state.dart';
import '../../state/cart_state.dart';
import '../../state/order_state.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _selectedPaymentMethod = 'cash'; // 'cash', 'instapay', 'card'
  String _fulfillmentType = 'home'; // 'home' or 'pickup'
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  bool _isPlacingOrder = false;
  bool _isLocating = false;
  bool _isLocationShared = false;
  String? _gpsCoordinates;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _shareCurrentLocation(bool isArabic) async {
    setState(() => _isLocating = true);

    try {
      final pos = await OrderService.determinePosition();
      if (!mounted) return;

      setState(() {
        _isLocating = false;
        // Only a real fix is shared. If the position could not be read the
        // field stays empty and the customer is told, rather than being sent a
        // made-up coordinate the pharmacist would trust.
        if (pos != null) {
          _isLocationShared = true;
          _gpsCoordinates =
              '${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}';
          _addressController.text = isArabic
              ? 'قرية بساط كريم الدين - موقع GPS مباشر: $_gpsCoordinates'
              : 'Besat Karim El-Din Village - Live GPS: $_gpsCoordinates';
        } else {
          _isLocationShared = false;
          _gpsCoordinates = null;
        }
      });

      if (pos == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF105B45),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFF4EE1A0), size: 22),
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

  void _confirmAndPlaceOrder(
    CartState cartState,
    OrderState orderState,
    bool isArabic,
  ) async {
    if (cartState.items.isEmpty) return;

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();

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

    setState(() => _isPlacingOrder = true);

    // Call Real Backend: create-order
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

    // 1. Instant Unique Order Number & ID (Local Confirmation within milliseconds!)
    final instantOrderNumber =
        'MH-${(DateTime.now().millisecondsSinceEpoch % 900000 + 100000)}';
    final instantOrderId =
        'ord-${DateTime.now().millisecondsSinceEpoch}';

    final cartItemsList = List<CartItem>.from(cartState.items);
    final subtotalAmount = cartState.subtotal;
    final totalAmount = _fulfillmentType == 'home' ? cartState.total : cartState.subtotal;
    final deliveryFeeAmount = _fulfillmentType == 'home' ? cartState.deliveryFee : 0.0;

    final newOrder = PharmacyOrder(
      id: instantOrderId,
      orderNumber: instantOrderNumber,
      items: cartItemsList,
      subtotal: subtotalAmount,
      deliveryFee: deliveryFeeAmount,
      total: totalAmount,
      patientName: name,
      patientPhone: phone,
      deliveryAddress: fullAddress,
      fulfillmentType: _fulfillmentType,
      paymentMethod: _selectedPaymentMethod,
      createdAt: DateTime.now(),
      estimatedArrivalAr: _fulfillmentType == 'home'
          ? 'الوصول المتوقع: 30 دقيقة'
          : 'جاهز خلال 15 دقيقة',
      estimatedArrivalEn: _fulfillmentType == 'home'
          ? 'Est. Arrival: 30 mins'
          : 'Ready in 15 mins',
      currentStageIndex: 1, // Stage 2: Rx review
      requiresAction: false,
      stages: PharmacyOrder.default8Stages(activeIndex: 1),
    );

    // Submit first, confirm second. The customer is told the order succeeded
    // only after the server accepted it; a failure keeps the cart intact and
    // offers a retry instead of a confirmation for an order nobody received.
    final result = await OrderService.submitOrder(
      customerName: name,
      customerPhone: phone,
      orderType: _fulfillmentType,
      deliveryAddress: fullAddress,
      customerNotes: 'الدفع: $_selectedPaymentMethod',
      items: cartItemsList,
      idempotencyKey:
          'cart_${newOrder.createdAt.millisecondsSinceEpoch}_$phone',
    );

    if (!mounted) return;

    if (!result.success || result.orderId == null) {
      setState(() => _isPlacingOrder = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Text(
            isArabic
                ? 'لم يتم إرسال طلبك. لم يصل للصيدلية، وسلتك كما هي. جرّب تاني.'
                : 'Your order was not sent. The pharmacy did not receive it and your cart is unchanged. Please try again.',
            style: const TextStyle(color: Colors.white, fontSize: 12.5),
          ),
          action: SnackBarAction(
            label: isArabic ? 'إعادة المحاولة' : 'Retry',
            textColor: const Color(0xFFFFD9D9),
            onPressed: () => _confirmAndPlaceOrder(cartState, orderState, isArabic),
          ),
        ),
      );
      return;
    }

    orderState.placeNewOrder(newOrder);
    orderState.attachServerOrder(
      localOrderId: newOrder.id,
      serverOrderId: result.orderId!,
      serverOrderNumber: result.orderNumber ?? newOrder.orderNumber,
    );
    cartState.clearCart();
    setState(() => _isPlacingOrder = false);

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
                    ? 'تم تأكيد طلبك #${newOrder.orderNumber}، جاري التجهيز والتوصيل مباشرة'
                    : 'Order #${newOrder.orderNumber} confirmed, preparing for direct delivery',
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

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cartState = context.watch<CartState>();
    final orderState = context.read<OrderState>();
    final isArabic = appState.isArabic;
    final items = cartState.items;

    if (items.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 44,
                      color: AppColors.outline,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    context.tr('empty_cart'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.tr('empty_cart_desc'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandMagenta,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(180, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => appState.setTab(1),
                    child: Text(
                      context.tr('browse_catalog'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header & Safe Order Guarantee
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('cart_title'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          '${cartState.totalItemCount} ${context.tr('cart_items_count')}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        context.tr('safe_order_guarantee'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3-Step Stepper Indicator (Scalable to fit any screen without overflow)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08105B45),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Step 1 Completed
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('step_cart'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 28,
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: AppColors.secondaryContainer,
                      ),

                      // Step 2 Active
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                '2',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('step_delivery'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 28,
                        height: 2,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        color: AppColors.surfaceContainerHigh,
                      ),

                      // Step 3 Inactive
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                '3',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            context.tr('step_confirm'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.outline,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Free Delivery Progress Banner (Guaranteed Zero Overflow)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.secondaryContainer,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.electric_bike_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            cartState.isEligibleForFreeDelivery
                                ? context.tr('free_delivery_achieved')
                                : (isArabic
                                    ? 'متبقي ${cartState.amountRemainingForFreeDelivery.money} ${context.tr('currency')} للشحن المجاني'
                                    : '${cartState.amountRemainingForFreeDelivery.money} ${context.tr('currency')} away from free delivery'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          cartState.isEligibleForFreeDelivery
                              ? (isArabic ? 'مجاناً' : 'FREE')
                              : '',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: cartState.freeDeliveryProgress,
                        backgroundColor: AppColors.surfaceContainerHigh,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Cart Items Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('cart_items_header'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    context.tr('expiry_check_passed'),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Cart Items List
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final cartItem = items[index];
                  final medicine = cartItem.medicine;

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08105B45),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0x1017231E),
                      ),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Medicine Thumbnail with Rx badge
                        Stack(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: const Icon(
                                  Icons.medication_rounded,
                                  size: 34,
                                  color: AppColors.secondary,
                                ),
                              ),
                            ),
                            if (medicine.isRxRequired)
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Container(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 1),
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.vertical(
                                      bottom: Radius.circular(8),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'Rx',
                                      style: TextStyle(
                                        color: AppColors.tertiaryFixed,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),

                        // Info & Controls
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      medicine.localizedName(isArabic),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppColors.outline,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () {
                                      cartState.removeFromCart(medicine.id);
                                    },
                                  ),
                                ],
                              ),
                              Text(
                                '${medicine.manufacturer} • ${medicine.localizedPackInfo(isArabic)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Price & Stepper Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${cartItem.totalPrice.money} ${context.tr('currency')}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Container(
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        InkWell(
                                          onTap: () => cartState
                                              .decrementQuantity(medicine.id),
                                          child: const Padding(
                                            padding: EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.remove,
                                              size: 15,
                                              color: AppColors.onSurface,
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Text(
                                            cartItem.quantity.toString(),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => cartState
                                              .incrementQuantity(medicine.id),
                                          child: const Padding(
                                            padding: EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.add,
                                              size: 15,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),

              // Customer Information & Delivery Details
              Text(
                context.tr('delivery_details'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),

              // Patient Name & Phone Inputs (Stacked full-width for clarity & easy typing)
              // Patient Name Block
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
                  prefixIcon: const Icon(Icons.badge_outlined,
                      size: 20, color: AppColors.primary),
                  hintText: context.tr('patient_name_input_hint'),
                  hintStyle: const TextStyle(
                    color: Color(0xFF88968E),
                    fontSize: 13,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
                  prefixIcon: const Icon(Icons.phone_iphone_rounded,
                      size: 20, color: AppColors.primary),
                  hintText: isArabic
                      ? 'رقم الهاتف للتواصل (11 رقمًا)'
                      : context.tr('patient_phone_input_hint'),
                  hintStyle: const TextStyle(
                    color: Color(0xFF88968E),
                    fontSize: 13,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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

              // Fulfillment Method Toggle (Home Delivery vs Store Pickup)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _fulfillmentType = 'home'),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _fulfillmentType == 'home'
                              ? AppColors.brandMagenta.withValues(alpha: 0.10)
                              : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _fulfillmentType == 'home'
                                ? AppColors.brandMagenta
                                : AppColors.outlineVariant,
                            width: _fulfillmentType == 'home' ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.home_work_outlined,
                              size: 18,
                              color: _fulfillmentType == 'home'
                                  ? AppColors.primary
                                  : AppColors.outline,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('home_delivery'),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    isArabic
                                        ? 'توصيل مبرد سريع'
                                        : 'Cold-chain dispatch',
                                    style: const TextStyle(
                                        fontSize: 10, color: AppColors.outline),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => setState(() => _fulfillmentType = 'pickup'),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _fulfillmentType == 'pickup'
                              ? AppColors.brandMagenta.withValues(alpha: 0.10)
                              : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _fulfillmentType == 'pickup'
                                ? AppColors.brandMagenta
                                : AppColors.outlineVariant,
                            width: _fulfillmentType == 'pickup' ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.storefront_outlined,
                              size: 18,
                              color: _fulfillmentType == 'pickup'
                                  ? AppColors.primary
                                  : AppColors.outline,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('store_pickup'),
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    isArabic
                                        ? 'فرع بساط كريم الدين'
                                        : 'Besat Karim El-Din',
                                    style: const TextStyle(
                                        fontSize: 10, color: AppColors.outline),
                                  ),
                                ],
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

              // Home Delivery Address Field + Share Location Button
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
                    // Share Location Action Button
                    InkWell(
                      onTap: _isLocating
                          ? null
                          : () => _shareCurrentLocation(isArabic),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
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
                      color: AppColors.primary,
                    ),
                    labelText: context.tr('delivery_address_hint'),
                    hintStyle: const TextStyle(
                      color: Color(0xFF6B7770),
                      fontSize: 13,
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
                            isArabic
                                ? 'تم قراءة موقعك من الجهاز'
                                : 'Your location was read from the device',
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
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_rounded,
                          color: AppColors.primary, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('branch_pickup_info'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Payment Methods - Cash on Delivery Only (No Bank Account)
              Row(
                children: [
                  Text(
                    context.tr('payment_methods'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFC8E6C9)),
                    ),
                    child: Text(
                      isArabic ? 'الدفع نقداً فقط' : 'Cash Only',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              _buildPaymentOption(
                value: 'cash',
                title: context.tr('cash_on_delivery'),
                subtitle: isArabic
                    ? 'الدفع نقداً عند استلام طلبك ومراجعته مع فريق الصيدلية'
                    : 'Pay in cash upon order delivery & inspection',
                icon: Icons.payments_outlined,
                isRecommended: true,
              ),
              const SizedBox(height: 24),

              // Bill Summary Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0x1217231E),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x08105B45),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildBillRow(
                      label: context.tr('subtotal'),
                      value:
                          '${cartState.subtotal.money} ${context.tr('currency')}',
                    ),
                    const SizedBox(height: 8),
                    _buildBillRow(
                      label: context.tr('delivery_fee'),
                      value: _fulfillmentType == 'home'
                          ? (cartState.deliveryFee == 0.0
                              ? (isArabic ? 'مجاناً' : 'FREE')
                              : '${cartState.deliveryFee.money} ${context.tr('currency')}')
                          : (isArabic ? 'استلام من الصيدلية' : 'Pickup'),
                      valueColor: _fulfillmentType != 'home' ||
                              cartState.deliveryFee == 0.0
                          ? AppColors.success
                          : AppColors.onSurface,
                    ),
                    const SizedBox(height: 8),
                    _buildBillRow(
                      label: context.tr('pharmacist_consult_fee'),
                      value: isArabic ? 'مجاناً' : 'FREE',
                      valueColor: AppColors.success,
                    ),
                    const Divider(height: 20),
                    _buildBillRow(
                      label: context.tr('total_amount'),
                      value:
                          '${(_fulfillmentType == 'home' ? cartState.total : cartState.subtotal).money} ${context.tr('currency')}',
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // Sticky Bottom Checkout Button
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          boxShadow: [
            BoxShadow(
              color: Color(0x1A105B45),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandMagenta,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _isPlacingOrder
                ? null
                : () => _confirmAndPlaceOrder(
                      cartState,
                      orderState,
                      isArabic,
                    ),
            child: _isPlacingOrder
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${context.tr('confirm_order_now')} • ${(_fulfillmentType == 'home' ? cartState.total : cartState.subtotal).money} ${context.tr('currency')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 18),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    bool isRecommended = false,
  }) {
    final isSelected = _selectedPaymentMethod == value;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _selectedPaymentMethod = value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondaryContainer.withValues(alpha: 0.35)
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0x1517231E),
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.outline,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      if (isRecommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryFixed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'سريع',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onTertiaryFixed,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _selectedPaymentMethod,
              activeColor: AppColors.brandMagenta,
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedPaymentMethod = val);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillRow({
    required String label,
    required String value,
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isBold ? 14 : 12,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
              color: isBold ? AppColors.onSurface : AppColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: isBold ? 16 : 12,
            fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
            color: valueColor ??
                (isBold ? AppColors.primary : AppColors.onSurface),
          ),
        ),
      ],
    );
  }
}
