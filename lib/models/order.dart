import 'cart_item.dart';
import 'medicine.dart';

class OrderStage {
  final int stageNumber;
  final String titleAr;
  final String titleEn;
  final String timeAr;
  final String timeEn;
  final bool isCompleted;
  final bool isCurrent;
  final String? noteAr;
  final String? noteEn;

  const OrderStage({
    required this.stageNumber,
    required this.titleAr,
    required this.titleEn,
    required this.timeAr,
    required this.timeEn,
    this.isCompleted = false,
    this.isCurrent = false,
    this.noteAr,
    this.noteEn,
  });

  String localizedTitle(bool isArabic) => isArabic ? titleAr : titleEn;
  String localizedTime(bool isArabic) => isArabic ? timeAr : timeEn;
  String? localizedNote(bool isArabic) => isArabic ? noteAr : noteEn;

  OrderStage copyWith({
    int? stageNumber,
    String? titleAr,
    String? titleEn,
    String? timeAr,
    String? timeEn,
    bool? isCompleted,
    bool? isCurrent,
    String? noteAr,
    String? noteEn,
  }) {
    return OrderStage(
      stageNumber: stageNumber ?? this.stageNumber,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      timeAr: timeAr ?? this.timeAr,
      timeEn: timeEn ?? this.timeEn,
      isCompleted: isCompleted ?? this.isCompleted,
      isCurrent: isCurrent ?? this.isCurrent,
      noteAr: noteAr ?? this.noteAr,
      noteEn: noteEn ?? this.noteEn,
    );
  }
}

class PharmacyOrder {
  final String id;
  final String orderNumber;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String patientName;
  final String patientPhone;
  final String deliveryAddress;
  final String fulfillmentType; // 'home' or 'pickup'
  final String paymentMethod; // 'cash', 'instapay', 'card'
  final DateTime createdAt;
  final String estimatedArrivalAr;
  final String estimatedArrivalEn;
  final int currentStageIndex;
  final List<OrderStage> stages;
  final bool requiresAction;
  final String? actionTitleAr;
  final String? actionTitleEn;
  final String? actionDescAr;
  final String? actionDescEn;
  final String? prescriptionImageUrl;
  final String? internalPharmacistNotes;
  final bool isPharmacistApproved;

  const PharmacyOrder({
    required this.id,
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.patientName,
    this.patientPhone = '01099238914',
    required this.deliveryAddress,
    required this.fulfillmentType,
    required this.paymentMethod,
    required this.createdAt,
    required this.estimatedArrivalAr,
    required this.estimatedArrivalEn,
    required this.currentStageIndex,
    required this.stages,
    this.requiresAction = false,
    this.actionTitleAr,
    this.actionTitleEn,
    this.actionDescAr,
    this.actionDescEn,
    this.prescriptionImageUrl,
    this.internalPharmacistNotes,
    this.isPharmacistApproved = false,
  });

  String localizedEstimatedArrival(bool isArabic) =>
      isArabic ? estimatedArrivalAr : estimatedArrivalEn;

  PharmacyOrder copyWith({
    String? id,
    String? orderNumber,
    List<CartItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? total,
    String? patientName,
    String? patientPhone,
    String? deliveryAddress,
    String? fulfillmentType,
    String? paymentMethod,
    DateTime? createdAt,
    String? estimatedArrivalAr,
    String? estimatedArrivalEn,
    int? currentStageIndex,
    List<OrderStage>? stages,
    bool? requiresAction,
    String? actionTitleAr,
    String? actionTitleEn,
    String? actionDescAr,
    String? actionDescEn,
    String? prescriptionImageUrl,
    String? internalPharmacistNotes,
    bool? isPharmacistApproved,
  }) {
    return PharmacyOrder(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      patientName: patientName ?? this.patientName,
      patientPhone: patientPhone ?? this.patientPhone,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      fulfillmentType: fulfillmentType ?? this.fulfillmentType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      estimatedArrivalAr: estimatedArrivalAr ?? this.estimatedArrivalAr,
      estimatedArrivalEn: estimatedArrivalEn ?? this.estimatedArrivalEn,
      currentStageIndex: currentStageIndex ?? this.currentStageIndex,
      stages: stages ?? this.stages,
      requiresAction: requiresAction ?? this.requiresAction,
      actionTitleAr: actionTitleAr ?? this.actionTitleAr,
      actionTitleEn: actionTitleEn ?? this.actionTitleEn,
      actionDescAr: actionDescAr ?? this.actionDescAr,
      actionDescEn: actionDescEn ?? this.actionDescEn,
      prescriptionImageUrl: prescriptionImageUrl ?? this.prescriptionImageUrl,
      internalPharmacistNotes: internalPharmacistNotes ?? this.internalPharmacistNotes,
      isPharmacistApproved: isPharmacistApproved ?? this.isPharmacistApproved,
    );
  }

  static List<OrderStage> realisticStages({
    int activeIndex = 1,
    String fulfillmentType = 'home',
  }) {
    final isHome = fulfillmentType == 'home';
    final stagesData = [
      {
        'ar': 'تم استلام الطلب بالصيدلية',
        'en': 'Order Received',
        'timeAr': 'منذ قليل',
        'timeEn': 'Just now',
        'noteAr': 'تم تسجيل طلبك بنجاح في صيدلية د. مها وجارٍ مراجعته من الصيدلي.',
        'noteEn': 'Order recorded at Dr. Maha Pharmacy & assigned to pharmacist.',
      },
      {
        'ar': 'المراجعة الصيدلانية وتدقيق الجرعات',
        'en': 'Clinical Review & Dosage Check',
        'timeAr': 'جارٍ الآن',
        'timeEn': 'In Progress',
        'noteAr': 'فحص الروشتة/الدواء، مطابقة التركيزات والتأكد من التوفر والحفظ المبرد.',
        'noteEn': 'Verifying prescription, dosages, and cold-chain requirements.',
      },
      {
        'ar': 'تجهيز وتغليف العلاج بأمان',
        'en': 'Preparation & Safe Packaging',
        'timeAr': 'المرحلة التالية',
        'timeEn': 'Next',
        'noteAr': 'جمع الأصناف من الصيدلية وتغليفها الآمن مع إرشادات الاستخدام المرفقة.',
        'noteEn': 'Gathering items with secure packaging & usage instructions.',
      },
      {
        'ar': isHome
            ? 'مع مندوب التوصيل (في الطريق إليك)'
            : 'جاهز للاستلام من الصيدلية',
        'en': isHome ? 'Out for Delivery' : 'Ready for Pickup',
        'timeAr': isHome ? 'خلال ١٥-٢٥ دقيقة' : 'جاهز بالفرع',
        'timeEn': isHome ? 'In 15-25 mins' : 'Ready at Branch',
        'noteAr': isHome
            ? 'طلبك مع مندوب التوصيل متجهاً لعنوانك في قرية بساط كريم الدين.'
            : 'طلبك جاهز للاستلام الآن بصيدلية د. مها في بساط كريم الدين.',
        'noteEn': isHome
            ? 'Courier is heading to your address in Besat Karim El-Din.'
            : 'Ready for pickup at Dr. Maha Pharmacy branch in Besat.',
      },
      {
        'ar': 'تم تسليم الأدوية للمريض بنجاح',
        'en': 'Delivered & Received',
        'timeAr': 'تم الاستلام',
        'timeEn': 'Received',
        'noteAr': 'تم تسليم العلاج لحضرتك بالسلامة، مع تمنياتنا لكم بالشفاء العاجل ودوام العافية',
        'noteEn': 'Medications safely received, wishing you full recovery and wellness',
      },
    ];

    return List.generate(stagesData.length, (index) {
      final s = stagesData[index];
      final isCompleted = index < activeIndex;
      final isCurrent = index == activeIndex;
      return OrderStage(
        stageNumber: index + 1,
        titleAr: s['ar']!,
        titleEn: s['en']!,
        timeAr: s['timeAr']!,
        timeEn: s['timeEn']!,
        noteAr: s['noteAr']!,
        noteEn: s['noteEn']!,
        isCompleted: isCompleted,
        isCurrent: isCurrent,
      );
    });
  }

  static List<OrderStage> default8Stages({
    int activeIndex = 1,
    String fulfillmentType = 'home',
  }) =>
      realisticStages(
        activeIndex: activeIndex,
        fulfillmentType: fulfillmentType,
      );

  static PharmacyOrder createSampleActiveOrder() {
    return PharmacyOrder(
      id: 'ord-9482',
      orderNumber: 'MH-9482',
      items: [
        CartItem(
          medicine: Medicine.sampleCatalog[0],
          quantity: 1,
        ),
        CartItem(
          medicine: Medicine.sampleCatalog[1],
          quantity: 1,
        ),
      ],
      subtotal: 125.00,
      deliveryFee: 15.0,
      total: 140.00,
      patientName: 'أحمد صقر',
      patientPhone: '01034677545',
      deliveryAddress: 'قرية بساط كريم الدين - بجوار المسجد الكبير',
      fulfillmentType: 'home',
      paymentMethod: 'cash',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      estimatedArrivalAr: 'الوصول المتوقع: ٢٠ دقيقة',
      estimatedArrivalEn: 'Est. Arrival: 20 mins',
      currentStageIndex: 1,
      requiresAction: false,
      actionTitleAr: null,
      actionTitleEn: null,
      actionDescAr: null,
      actionDescEn: null,
      prescriptionImageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      internalPharmacistNotes: 'روشتة كشف دوري، الحفظ مبرد مع إرشادات الاستخدام.',
      isPharmacistApproved: true,
      stages: realisticStages(activeIndex: 1, fulfillmentType: 'home'),
    );
  }
}
