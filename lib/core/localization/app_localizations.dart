import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('ar'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'ar': {
      // General & Header
      'app_name': 'صيدلية د. مها سليمان',
      'app_name_short': 'صيدلية د. مها',
      'app_subtitle': 'قرية بساط كريم الدين',
      'branch_name': 'صيدلية د/ مها أحمد سليمان • قرية بساط كريم الدين',
      'greeting': 'صيدلية د. مها أحمد سليمان',
      'patient_prayer':
          'أهلاً بيك في صيدلية د. مها سليمان — دواء أصلي، واستشارة صادقة، وتوصيل لباب البيت.',
      'vip_badge': 'رعاية وشفاء',
      'lang_switch': 'EN',
      'lang_current': 'العربية',

      // Search & Actions
      'search_placeholder': 'ابحث عن دواء، مكملات، أو منتج تجميلي...',
      'search_catalog_hint': 'ابحث بالاسم التجاري، العلمي، أو رقم الباركود...',
      'scan_qr': 'مسح الباركود',
      'voice_search': 'بحث صوتي',
      'all': 'الكل',
      'view_all': 'عرض الكل',

      // Apothecary Hero Banner
      'verified_supervision': 'بإشراف مباشر من د. مها أحمد',
      'hero_title': 'صرف دوائي موثق ومعتمد',
      'hero_desc':
          'مراجعة الروشتات والوصفات الطبية في أقل من 15 دقيقة بواسطة صيادلة مرخصين وبأعلى معايير الحفظ الدوائي.',
      'order_medication': 'اطلب دوائك',
      'browse_catalog': 'تصفح الأدوية',

      // Quick Order Drawer & Location
      'quick_order_title': 'طلب دواء مباشر واستشارة',
      'close_drawer': 'إغلاق الصندوق',
      'fulfillment_type': 'نوع الاستلام والتوصيل',
      'home_delivery': 'توصيل منزلي (بساط كريم الدين)',
      'home_delivery_desc': 'خدمة حصرية وسريعة داخل قرية بساط كريم الدين فقط (15-20 دقيقة)',
      'store_pickup': 'استلام من الصيدلية',
      'store_pickup_desc': 'صيدلية د. مها - بساط كريم الدين • جاهز خلال 10 دقائق',
      'free_tag': 'مجاناً',
      'delivery_address_hint': 'العنوان أو الشارع داخل قرية بساط كريم الدين بالتفصيل...',
      'branch_pickup_info':
          'صيدلية د. مها - فرع قرية بساط كريم الدين\nالتجهيز الفوري بدون أي رسوم، الحفظ مبرد ومضمون',
      'medicine_notes_hint': 'اكتب اسم الدواء، التركيز، أو الكمية المطلوبة...',
      'attach_rx_photo': 'إرفاق صورة الروشتة (اختياري)',
      'send_to_pharmacist': 'إرسال الطلب للصيدلي',
      'available_24_7': 'متاح 24 ساعة',
      'quick_order_success':
          'تم استلام طلبك، سيتواصل معك فريق الصيدلة لتأكيد الطلب والتوصيل في بساط كريم الدين',
      'patient_name_input_label': 'اسم المريض بالكامل',
      'patient_name_input_hint': 'الاسم ثلاثي للتسجيل بالملف الطبي',
      'patient_phone_input_label': 'رقم الهاتف للتواصل وتأكيد الطلب',
      'patient_phone_input_hint': 'مثال: 01012345678',
      'share_location_btn': 'مشاركة موقعي الحالي في بساط (GPS)',
      'locating_gps': 'جارٍ تحديد موقعك عبر الأقمار الصناعية...',
      'location_pinned': 'تم تحديد موقعك بدقة داخل قرية بساط كريم الدين',
      'location_accuracy': 'دقة GPS: ±3 أمتار • موجه لفريق صيدلية د. مها ببساط',
      'required_name_phone': 'يرجى إدخال الاسم ورقم الهاتف لمتابعة الطلب',
      'required_address': 'يرجى كتابة عنوان التوصيل داخل قرية بساط كريم الدين أو مشاركة موقعك GPS',

      // Active Order Sneak Peek
      'active_order_title': 'طلب #MH-8924',
      'under_review': 'قيد المراجعة',
      'pharmacist_review': 'مراجعة الصيدلي',
      'preparation': 'تجهيز الدواء',
      'out_for_delivery': 'في طريق التسليم',
      'est_dispatch': 'الوقت المتوقع للإرسال: 25 دقيقة',
      'track_details': 'التفاصيل',

      // Categories
      'departments': 'الأقسام الصيدلانية',
      'cat_chronic': 'أدوية مزمنة',
      'cat_pain': 'مسكنات الألم',
      'cat_mom_baby': 'الأمومة والطفل',
      'cat_derma': 'صحة البشرة',
      'cat_devices': 'أجهزة طبية',
      'cat_vitamins': 'فيتامينات ومكملات',

      // Clinical Assurance Banner
      'clinical_banner_title': 'صيدلية مرخصة • إشراف صيدلي مباشر',
      'clinical_banner_desc':
          'تخضع الأدوية للتدقيق السريري قبل التجهيز. لا يتم استبدال أي صنف دون موافقتكم.',

      // Catalog & Filters
      'sort_relevance': 'الترتيب: الأكثر تطابقاً',
      'sort_price_low': 'السعر: من الأقل للأعلى',
      'sort_price_high': 'السعر: من الأعلى للأقل',
      'rx_only': 'بوصفة فقط',
      'rx_required': 'وصفة طبية Rx',
      'chronic_refill': 'دواء مزمن',
      'verified_stock': 'متوفر',
      'out_of_stock': 'غير متوفر',
      'add_to_order': 'إضافة للطلب',
      'currency': 'ج.م',
      'official_price': 'السعر الحالي',

      // Product Details
      'chronic_item_tag': 'صنف مسجل بجدول الرعاية المزمنة',
      'temp_alert': 'حفظ أقل من 25 درجة مئوية',
      'authentic_seal': 'أصلي وموثوق 100%',
      'read_leaflet': 'استعراض النشرة المعتمدة (PDF)',
      'clinical_overview': 'نظرة إكلينيكية ودواعي الاستعمال',
      'dosage_instructions': 'تعليمات الجرعة والاستخدام',
      'precautions': 'تحذيرات وتفاعلات دوائية هامة',
      'add_to_cart': 'أضف للسلة',
      'consult_pharmacist': 'استشارة د. مها',
      'item_added_to_cart': 'تمت إضافة الصنف إلى سلة المشتريات',

      // Prescription Upload
      'rx_desk_active': 'فريق التدقيق الصيدلي بيراجع الروشتة',
      'rx_desk_desc':
          'ارفع وصفتك الطبية ليقوم الصيدلي بالتحقق منها وتأكيد التوفر خلال دقائق، والتأكد من سلامة الجرعات والتعارضات الدوائية.',
      'step_1_attach': '1. إرفاق الوصفة الطبية',
      'max_upload_size': 'أقصى حجم 15 ميغابايت • JPG, PNG, PDF',
      'take_photo': 'التقاط بالكاميرا',
      'take_photo_sub': 'صورة واضحة بالهاتف',
      'gallery_upload': 'المعرض أو ملف PDF',
      'gallery_upload_sub': 'ملفات إلكترونية وصور',
      'retake': 'إعادة التقاط',
      'remove': 'حذف',
      'prescription_verified_badge': 'ملف مرفق',
      'step_2_details': '2. تفاصيل المريض والتأمين',
      'patient_name_label': 'اسم المريض بالكامل',
      'insurance_num_label': 'رقم بطاقة التأمين (اختياري)',
      'notes_pharmacist_label': 'ملاحظات للصيدلي أو أعراض خاصة',
      'allow_substitutes':
          'أوافق على اقتراح بدائل دوائية مطابقة في حالة نقص الصنف الأصلي',
      'submit_prescription': 'إرسال الروشتة للمراجعة الفورية',

      // Cart & Checkout
      'cart_title': 'سلة المشتريات والدفع',
      'cart_items_count': 'أصناف',
      'safe_order_guarantee': 'طلب آمن وموثّق',
      'step_cart': 'السلة',
      'step_delivery': 'التوصيل والدفع',
      'step_confirm': 'التأكيد',
      'cart_items_header': 'الأدوية والمستحضرات المضافة',
      'expiry_check_passed': 'فحص الصلاحية معتمد',
      'free_delivery_progress': 'توصيل مباشر داخل قرية بساط كريم الدين',
      'free_delivery_achieved': 'التوصيل مجاني داخل قرية بساط كريم الدين',
      'delivery_details': 'تفاصيل التوصيل في بساط كريم الدين',
      'payment_methods': 'طريقة الدفع',
      'cash_on_delivery': 'الدفع نقداً عند الاستلام',
      'cash_desc': 'الدفع نقداً عند استلام ومراجعة طلبك (كاش فقط)',
      'instapay_vodafone': 'إنستاباي / فودافون كاش (InstaPay)',
      'instapay_desc': 'تحويل فوري وسريع ومؤمن',
      'card_payment': 'بطاقة بنكية (فيزا / ماستركارد)',
      'card_desc': 'دفع إلكتروني فوري',
      'bill_summary': 'ملخص الفاتورة',
      'subtotal': 'إجمالي الأدوية',
      'delivery_fee': 'رسوم التوصيل المبرد',
      'pharmacist_consult_fee': 'المراجعة الصيدلانية',
      'total_amount': 'المجموع الكلي',
      'confirm_order_now': 'تأكيد وإتمام الطلب',
      'empty_cart': 'سلة المشتريات فارغة',
      'empty_cart_desc': 'تصفح قائمة الأدوية والمستلزمات وأضف ما تحتاجه لسلتك.',

      // Order Tracking
      'action_required': 'مطلوب موافقتك',
      'est_arrival': 'الوصول المتوقع: 35 دقيقة',
      'patient_label': 'المريض/المريضة:',
      'supervising_pharmacist': 'الصيدلانية المسؤولة',
      'pharmacist_name': 'د. مها أحمد سليمان',
      'license_num': 'تحت إشراف الصيدلي المسؤول',
      'journey_title': 'مسار التتبع الصيدلاني',
      'stage_count': 'المرحلة 4 من 8',
      'stage_received': 'تم الاستلام',
      'stage_rx_review': 'مراجعة الروشتة',
      'stage_stock': 'التحقق من التوفر',
      'stage_consult': 'استشارة الصيدلي',
      'stage_cold_pack': 'التغليف المبرد',
      'stage_dispatched': 'خروج الشحنة',
      'stage_rider_near': 'الطلب يقترب من موقعك',
      'stage_delivered': 'تم الاستلام بنجاح',
      'action_card_title': 'استشارة دوائية من د. مها:',
      'action_card_desc':
          'صنف "كونكور 5 مجم" متوفر، ولكن يُفضل مراجعة قياس النبض اليومي مع الطبيب. هل ترغب في إضافة شريط قياس ضغط مجاناً للمتابعة؟',
      'action_approve': 'نعم، أوافق على الإضافة',
      'action_decline': 'الاستمرار بدون إضافات',
      'rider_name': 'صيدلية د. مها أحمد سليمان',
      'rider_vehicle': 'توصيل وتبريد صيدلاني آمن ومباشر (Cold Chain)',
      'call_rider': 'اتصال بالصيدلية',
      'chat_pharmacist': 'محادثة الصيدلية',

      // Navigation
      'nav_home': 'الرئيسية',
      'nav_catalog': 'الأدوية',
      'nav_prescriptions': 'الروشتات',
      'nav_orders': 'تتبع الطلب',
      'nav_cart': 'السلة',
      'nav_profile': 'حسابي',
    },
    'en': {
      // General & Header
      'app_name': 'Dr. Maha Pharmacy',
      'app_name_short': 'Dr. Maha',
      'app_subtitle': 'Besat Karim El-Din Village',
      'branch_name': 'Dr. Maha Pharmacy • Besat Karim El-Din Village',
      'greeting': 'Dr. Maha Pharmacy',
      'patient_prayer':
          'Wishing speedy recovery, complete healing, and lasting wellness to all patients',
      'vip_badge': 'Patient Care & Wellness',
      'lang_switch': 'AR',
      'lang_current': 'English',

      // Search & Actions
      'search_placeholder': 'Search medications, cosmetics, vitamins...',
      'search_catalog_hint':
          'Search by brand name, active molecule, or barcode...',
      'scan_qr': 'Scan Barcode',
      'voice_search': 'Voice Search',
      'all': 'All',
      'view_all': 'View All',

      // Apothecary Hero Banner
      'verified_supervision': 'Supervised by Dr. Maha Ahmed',
      'hero_title': 'Pharmacist-Verified Dispensing',
      'hero_desc':
          'Prescriptions reviewed in under 15 minutes by certified clinical pharmacists. Fully authentic & cold-chain insured.',
      'order_medication': 'Order Medication',
      'browse_catalog': 'Browse Catalog',

      // Quick Order Drawer & Location
      'quick_order_title': 'Direct Medication Order',
      'close_drawer': 'Close Drawer',
      'fulfillment_type': 'Fulfillment Method',
      'home_delivery': 'Home Delivery (Besat Karim El-Din)',
      'home_delivery_desc': 'Exclusive express delivery inside Besat Karim El-Din village (15-20m)',
      'store_pickup': 'Store Pickup',
      'store_pickup_desc': 'Dr. Maha Pharmacy - Besat Karim El-Din • Ready in 10m',
      'free_tag': 'Free',
      'delivery_address_hint': 'Street or landmark in Besat Karim El-Din village...',
      'branch_pickup_info':
          'Dr. Maha Pharmacy • Besat Karim El-Din Village\nImmediate preparation, 100% free with cold-chain care',
      'medicine_notes_hint': 'Enter medicine name, dosage, or quantity...',
      'attach_rx_photo': 'Attach Rx Photo (Optional)',
      'send_to_pharmacist': 'Send to Pharmacist',
      'available_24_7': 'Available 24/7',
      'quick_order_success':
          'Your order has been received, Dr. Maha pharmacy team will contact you shortly',
      'patient_name_input_label': 'Full Patient Name',
      'patient_name_input_hint': 'Enter patient full name for medical file',
      'patient_phone_input_label': 'Phone Number for Confirmation',
      'patient_phone_input_hint': 'e.g. 01012345678',
      'share_location_btn': 'Share Location in Besat (GPS)',
      'locating_gps': 'Acquiring high-accuracy GPS coordinates in Besat...',
      'location_pinned': 'Location Pinned (Besat Karim El-Din, Dakahlia)',
      'location_accuracy': 'GPS Accuracy: ±3m • Ready for Dr. Maha Pharmacy Delivery',
      'required_name_phone': 'Please enter patient name and phone number',
      'required_address':
          'Please enter delivery address in Besat Karim El-Din or share your GPS location',

      // Active Order Sneak Peek
      'active_order_title': 'Order #MH-8924',
      'under_review': 'Under Review',
      'pharmacist_review': 'Pharmacist Review',
      'preparation': 'Preparation',
      'out_for_delivery': 'Out for Delivery',
      'est_dispatch': 'Estimated dispatch in 25 mins',
      'track_details': 'Track',

      // Categories
      'departments': 'Healthcare Departments',
      'cat_chronic': 'Chronic Care',
      'cat_pain': 'Pain Relief',
      'cat_mom_baby': 'Baby & Mom',
      'cat_derma': 'Skin Health',
      'cat_devices': 'Medical Devices',
      'cat_vitamins': 'Vitamins & Immunity',

      // Clinical Assurance Banner
      'clinical_banner_title':
          'Licensed Pharmacy • Direct Pharmacist Oversight',
      'clinical_banner_desc':
          'Prescriptions undergo clinical verification before dispatch. Zero substitutions without prior consent.',

      // Catalog & Filters
      'sort_relevance': 'Sort: Relevance',
      'sort_price_low': 'Price: Low to High',
      'sort_price_high': 'Price: High to Low',
      'rx_only': 'Rx Only',
      'rx_required': 'Rx Required',
      'chronic_refill': 'Chronic Refill',
      'verified_stock': 'In Stock',
      'out_of_stock': 'Out of Stock',
      'add_to_order': 'Add to Order',
      'currency': 'EGP',
      'official_price': 'Regulated Price',

      // Product Details
      'chronic_item_tag': 'Registered Chronic Care Molecule',
      'temp_alert': 'Store below 25°C',
      'authentic_seal': '100% Authentic & Certified',
      'read_leaflet': 'Read Official Leaflet (PDF)',
      'clinical_overview': 'Clinical Overview & Indications',
      'dosage_instructions': 'Dosage & Administration Guidelines',
      'precautions': 'Crucial Precautions & Interactions',
      'add_to_cart': 'Add to Cart',
      'consult_pharmacist': 'Ask Dr. Maha',
      'item_added_to_cart': 'Item added to your basket',

      // Prescription Upload
      'rx_desk_active': 'Prescriptions are reviewed by the pharmacist',
      'rx_desk_desc':
          'Upload your prescription or insurance approval. Our clinical team reviews dosage, interactions, and verifies genuine stock in real-time.',
      'step_1_attach': '1. Add Prescription Document',
      'max_upload_size': 'Max 15MB • JPG, PNG, PDF',
      'take_photo': 'Take Photo',
      'take_photo_sub': 'Clear mobile snapshot',
      'gallery_upload': 'From Gallery / PDF',
      'gallery_upload_sub': 'e-Prescriptions & docs',
      'retake': 'Retake',
      'remove': 'Remove',
      'prescription_verified_badge': 'File attached',
      'step_2_details': '2. Patient & Insurance Details',
      'patient_name_label': 'Full Patient Name',
      'insurance_num_label': 'Insurance Card Number (Optional)',
      'notes_pharmacist_label': 'Clinical Notes or Specific Symptoms',
      'allow_substitutes':
          'I approve equivalent generic substitution if original brand is unavailable',
      'submit_prescription': 'Submit Prescription for Review',

      // Cart & Checkout
      'cart_title': 'Shopping Basket & Checkout',
      'cart_items_count': 'items',
      'safe_order_guarantee': 'Safe & Verified Order',
      'step_cart': 'Cart',
      'step_delivery': 'Delivery & Payment',
      'step_confirm': 'Confirmation',
      'cart_items_header': 'Medications & Health Items',
      'expiry_check_passed': 'Expiry Verification Confirmed',
      'free_delivery_progress': 'Direct delivery within Besat Karim El-Din',
      'free_delivery_achieved': 'Free delivery confirmed for Besat Karim El-Din',
      'delivery_details': 'Delivery Details',
      'payment_methods': 'Payment Method',
      'cash_on_delivery': 'Cash on Delivery (COD)',
      'cash_desc': 'Pay in cash upon order delivery & inspection (Cash only)',
      'instapay_vodafone': 'InstaPay / Vodafone Cash',
      'instapay_desc': 'Instant secure Egyptian electronic payment',
      'card_payment': 'Credit / Debit Card',
      'card_desc': 'Visa & MasterCard instant checkout',
      'bill_summary': 'Bill Summary',
      'subtotal': 'Medications Subtotal',
      'delivery_fee': 'Cold-Chain Delivery',
      'pharmacist_consult_fee': 'Pharmacist Clinical Review',
      'total_amount': 'Total Amount',
      'confirm_order_now': 'Confirm & Place Order',
      'empty_cart': 'Your basket is empty',
      'empty_cart_desc':
          'Browse our catalog and add your medications or wellness items.',

      // Order Tracking
      'action_required': 'Action Required',
      'est_arrival': 'Est. Arrival: 35 mins',
      'patient_label': 'Patient:',
      'supervising_pharmacist': 'Head Pharmacist',
      'pharmacist_name': 'Dr. Maha Ahmed Soliman',
      'license_num': 'Under the supervising pharmacist',
      'journey_title': 'Clinical Order Journey',
      'stage_count': 'Stage 4 of 8',
      'stage_received': 'Order Received',
      'stage_rx_review': 'Rx Review',
      'stage_stock': 'Stock Verified',
      'stage_consult': 'Pharmacist Consultation',
      'stage_cold_pack': 'Cold Packaging',
      'stage_dispatched': 'Out for Delivery',
      'stage_rider_near': 'Order Arriving Soon',
      'stage_delivered': 'Received Successfully',
      'action_card_title': 'Clinical Insight from Dr. Maha:',
      'action_card_desc':
          'Concor 5mg is in stock. Would you like a complimentary BP tracking log card included with your order?',
      'action_approve': 'Yes, Include BP Log',
      'action_decline': 'Continue Without Extras',
      'rider_name': 'Dr. Maha Soliman Pharmacy',
      'rider_vehicle': 'Direct Temperature-Controlled Medical Delivery',
      'call_rider': 'Call Pharmacy',
      'chat_pharmacist': 'Chat with Pharmacist',

      // Navigation
      'nav_home': 'Home',
      'nav_catalog': 'Medicines',
      'nav_prescriptions': 'Prescriptions',
      'nav_orders': 'Tracking',
      'nav_cart': 'Basket',
      'nav_profile': 'Profile',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  String tr(String key) {
    return AppLocalizations.of(this).translate(key);
  }

  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
}

