import '../core/constants/app_constants.dart';
import 'product_photos.dart';

class Medicine {
  final String id;
  final String nameAr;
  final String nameEn;
  final String moleculeAr;
  final String moleculeEn;
  final String dosage;
  final String packInfoAr;
  final String packInfoEn;
  final String manufacturer;
  final String categorySlug;
  final double price;
  final double? oldPrice;
  final bool isRxRequired;
  final bool isChronic;
  final bool inStock;
  final String tempConditionAr;
  final String tempConditionEn;
  final String imageUrl;

  /// What the card shows: the verified pack photo when one exists, and the
  /// drawn package only as a fallback for an id with no photo.
  String get cardImage => productPhotoFiles[id] ?? packageAsset;

  /// Generic package artwork for this product. A shared set of neutral
  /// drawings, chosen by dosage form so the grid stays even, with a second
  /// variant per form picked per product so a row of tablets is not the same
  /// drawing repeated. No brand marks, no lettering.
  String get packageAsset {
    final d = '$dosage $packInfoAr $packInfoEn'.toLowerCase();
    bool has(List<String> keys) => keys.any(d.contains);
    String form;
    if (has(['شراب', 'سائل', 'قطرة', 'سيرب', 'syrup', 'drop', 'liquid'])) {
      form = 'bottle';
    } else if (has(['كريم', 'مرهم', 'جل', 'لبوس', 'cream', 'ointment', 'gel', 'suppos'])) {
      form = 'tube';
    } else if (has(['فوار', 'أكياس', 'اكياس', 'مسحوق', 'sachet', 'powder', 'granules'])) {
      form = 'sachet';
    } else if (has(['قرص', 'أقراص', 'اقراص', 'كبسول', 'أمبول', 'امبول', 'tablet', 'capsule', 'blister'])) {
      form = 'blister';
    } else {
      form = 'box';
    }
    final variant = id.codeUnits.fold<int>(0, (a, b) => a + b).isEven ? 'a' : 'b';
    return 'assets/images/pack/${form}_$variant.jpg';
  }

  final String descriptionAr;
  final String descriptionEn;
  final String dosageUsageAr;
  final String dosageUsageEn;
  final String precautionsAr;
  final String precautionsEn;
  final String pharmacistTipAr;
  final String pharmacistTipEn;

  const Medicine({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.moleculeAr,
    required this.moleculeEn,
    required this.dosage,
    required this.packInfoAr,
    required this.packInfoEn,
    required this.manufacturer,
    required this.categorySlug,
    required this.price,
    this.oldPrice,
    required this.isRxRequired,
    required this.isChronic,
    this.inStock = true,
    this.tempConditionAr = 'حفظ أقل من 25 درجة مئوية',
    this.tempConditionEn = 'Store below 25°C',
    required this.imageUrl,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.dosageUsageAr,
    required this.dosageUsageEn,
    required this.precautionsAr,
    required this.precautionsEn,
    this.pharmacistTipAr = 'احرص على الالتزام بالجرعات المحددة واستشر صيدلية د. مها عند أي استفسار.',
    this.pharmacistTipEn = 'Adhere strictly to designated dosing and consult Dr. Maha Pharmacy for clinical guidance.',
  });

  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;
  String localizedMolecule(bool isArabic) => isArabic ? moleculeAr : moleculeEn;
  String localizedPackInfo(bool isArabic) => isArabic ? packInfoAr : packInfoEn;
  String localizedDescription(bool isArabic) => isArabic ? descriptionAr : descriptionEn;
  String localizedDosageUsage(bool isArabic) => isArabic ? dosageUsageAr : dosageUsageEn;
  String localizedPrecautions(bool isArabic) => isArabic ? precautionsAr : precautionsEn;
  String localizedTempCondition(bool isArabic) => isArabic ? tempConditionAr : tempConditionEn;
  String localizedPharmacistTip(bool isArabic) => isArabic ? pharmacistTipAr : pharmacistTipEn;

  static List<Medicine> get sampleCatalog => [
    // ==========================================
    // 1. أدوية الأمراض المزمنة والرعاية الطويلة (CHRONIC CARE)
    // ==========================================
    const Medicine(
      id: 'med-01',
      nameAr: 'كونكور 5 مجم',
      nameEn: 'Concor 5mg',
      moleculeAr: 'بيسوبرولول فومارات',
      moleculeEn: 'Bisoprolol Fumarate',
      dosage: '5 mg',
      packInfoAr: '30 قرص مغلف شكل قلب',
      packInfoEn: '30 Heart-shaped Film-coated Tablets',
      manufacturer: 'Merck Healthcare',
      categorySlug: 'chronic',
      price: 24.50,
      oldPrice: null,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الرطوبة',
      tempConditionEn: 'Store below 25°C in a dry place',
      imageUrl: AppConstants.concorImgUrl,
      descriptionAr:
          'مُثبط انتقائي لمستقبلات بيتا-1، يعمل على تنظيم نبضات القلب وخفض ضغط الدم المرتفع والوقاية من أزمات الذبحة الصدرية وقصور القلب المزمن.',
      descriptionEn:
          'Selective beta-1 adrenergic receptor blocker prescribed for hypertension, angina pectoris, and stable chronic heart failure.',
      dosageUsageAr:
          'قرص واحد يومياً صباحاً في نفس الموعد مع كوب ماء كامل، قبل أو بعد الإفطار. لا توقفه فجأة.',
      dosageUsageEn:
          'One tablet daily in the morning with water, with or without breakfast. Never discontinue abruptly.',
      pharmacistTipAr:
          'خده كل يوم في نفس الميعاد صباحاً. يُفضل قياس النبض قبل القرص (لو أقل من 50 نبضة تواصل معنا فوراً بالصيدلية)، وبلاش توقفه فجأة نهائياً.',
      pharmacistTipEn:
          'Take at the same time each morning. Monitor resting pulse; if below 50 bpm contact our pharmacy immediately. Never stop suddenly.',
      precautionsAr:
          'يُمنع للمرضى الذين يعانون من بطء ضربات القلب الشديد أو الربو الحاد. يجب فحص النبض وضغط الدم دورياً.',
      precautionsEn:
          'Contraindicated in severe bradycardia and acute bronchial asthma. Periodic pulse and blood pressure monitoring recommended.',
    ),
    const Medicine(
      id: 'med-02',
      nameAr: 'ليبيتور 20 مجم',
      nameEn: 'Lipitor 20mg',
      moleculeAr: 'أتورفاستاتين كالسيوم',
      moleculeEn: 'Atorvastatin Calcium',
      dosage: '20 mg',
      packInfoAr: '30 قرص مغلف',
      packInfoEn: '30 Film-coated Tablets',
      manufacturer: 'Pfizer',
      categorySlug: 'chronic',
      price: 58.20,
      oldPrice: 64.00,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: AppConstants.lipitorImgUrl,
      descriptionAr:
          'خافض لمستويات الكوليسترول الضار (LDL) والدهون الثلاثية في الدم، يعمل على حماية الشرايين التاجية وتقليل مخاطر الجلطات وتصلب الشرايين.',
      descriptionEn:
          'HMG-CoA reductase inhibitor that reduces LDL cholesterol and triglycerides while elevating protective HDL levels.',
      dosageUsageAr:
          'قرص واحد يومياً مساءً قبل النوم، ويفضل مع نظام غذائي متوازن وقليل الدهون.',
      dosageUsageEn:
          'One tablet taken once daily in the evening, ideally accompanying a heart-healthy diet.',
      pharmacistTipAr:
          'التوقيت الذهبي لليبيتور هو المساء أو قبل النوم؛ لأن إنزيم تصنيع الكوليسترول في الكبد ينشط ليلاً. تجنب عصير الجريب فروت أثناء فترة العلاج.',
      pharmacistTipEn:
          'Optimal timing is evening or bedtime as hepatic cholesterol synthesis peaks at night. Avoid grapefruit juice during treatment.',
      precautionsAr:
          'يجب إبلاغ الصيدلي أو الطبيب فوراً عند الشعور بآلام أو ضعف عضلي غير مبرر. يمنع أثناء الحمل والرضاعة.',
      precautionsEn:
          'Advise your pharmacist or physician immediately if unexplained muscle pain occurs. Contraindicated during pregnancy.',
    ),
    const Medicine(
      id: 'med-03',
      nameAr: 'جلوكوفاج 1000 مجم',
      nameEn: 'Glucophage 1000mg',
      moleculeAr: 'ميتفورمين هيدروكلوريد',
      moleculeEn: 'Metformin Hydrochloride',
      dosage: '1000 mg',
      packInfoAr: '30 قرص ممتد المفعول',
      packInfoEn: '30 Extended-release Tablets',
      manufacturer: 'Merck Serono',
      categorySlug: 'chronic',
      price: 36.00,
      oldPrice: 40.00,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية في مكان جاف',
      tempConditionEn: 'Store below 25°C in a dry place',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'الخيار الذهبي الأول عالمياً لتنظيم مستويات السكر في الدم لمرضى السكري من النوع الثاني، يزيد حساسية الخلايا للإنسولين ويقلل إنتاج الجلوكوز.',
      descriptionEn:
          'First-line biguanide antihyperglycemic agent for Type 2 diabetes that enhances peripheral insulin sensitivity.',
      dosageUsageAr:
          'قرص واحد إلى مرتين يومياً وسط الوجبة الرئيسية أو بعدها مباشرة مع كوب ماء كبير.',
      dosageUsageEn:
          '1 tablet once or twice daily during or immediately after meals with plenty of water.',
      pharmacistTipAr:
          'تناوله دائماً في منتصف وجبة الغداء أو بعدها مباشرة لتتجنب تماماً أي اضطراب بالمعدة. واحرص على شرب مياه وفيرة على مدار اليوم لدعم الكلى.',
      pharmacistTipEn:
          'Always take mid-meal or immediately post-meal to eliminate gastrointestinal upset. Drink ample water throughout the day.',
      precautionsAr:
          'يجب إيقاف الدواء مؤقتاً قبل إجراء أي أشعة بالصبغة بـ 48 ساعة. يُمنع لمرضى القصور الكلوي الشديد.',
      precautionsEn:
          'Discontinue 48h prior to contrast dye radiologic procedures. Contraindicated in severe renal impairment.',
    ),
    const Medicine(
      id: 'med-04',
      nameAr: 'أسبوسيد أطفال 75 مجم',
      nameEn: 'Aspocid 75mg Chewable',
      moleculeAr: 'حمض أسيتيل ساليسيليك',
      moleculeEn: 'Acetylsalicylic Acid',
      dosage: '75 mg',
      packInfoAr: '30 قرص للمضغ بنكهة البرتقال',
      packInfoEn: '30 Orange-flavored Chewable Tablets',
      manufacturer: 'CID Pharma',
      categorySlug: 'chronic',
      price: 12.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'جرعة وقائية يومية مضادة لتجمع الصفائح الدموية، تحافظ على سيولة الدم وتقي من جلطات الشرايين التاجية والنوبات الدماغية الوعائية.',
      descriptionEn:
          'Low-dose cardioprotective antiplatelet medication designed to prevent arterial thrombosis and recurrent ischemic events.',
      dosageUsageAr:
          'قرص واحد يومياً بعد وجبة الغداء يمضغ جيداً ثم يشرب بعده كوب ماء.',
      dosageUsageEn:
          'One chewable tablet daily after lunch, followed by a full glass of water.',
      pharmacistTipAr:
          'بلاش تاخده على معدة فاضية أبداً! امضغه بعد الغداء مباشرة مع كوب ماء كامل لحماية جدار المعدة، واستشرنا لو كنت بتاخد مسكنات تانية.',
      pharmacistTipEn:
          'Never take on an empty stomach. Chew thoroughly after a substantive meal with water to safeguard gastric lining.',
      precautionsAr:
          'يُمنع لمرضى قرحة المعدة النشطة واضطرابات النزيف، ولا يُعطى للأطفال دون 16 سنة في نزلات الإنفلونزا منعاً لمتلازمة راي.',
      precautionsEn:
          'Contraindicated in active peptic ulceration or bleeding diathesis. Do not administer to febrile children due to Reye syndrome.',
    ),
    const Medicine(
      id: 'med-05',
      nameAr: 'نيكسيوم 40 مجم',
      nameEn: 'Nexium 40mg',
      moleculeAr: 'إيزوميبرازول ماغنسيوم',
      moleculeEn: 'Esomeprazole Magnesium',
      dosage: '40 mg',
      packInfoAr: '28 قرص مقاوم لعصارة المعدة',
      packInfoEn: '28 Gastro-resistant Tablets',
      manufacturer: 'AstraZeneca',
      categorySlug: 'chronic',
      price: 92.00,
      oldPrice: 98.00,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية في العبوة الأصلية',
      tempConditionEn: 'Store below 30°C in original packaging',
      imageUrl: AppConstants.nexiumImgUrl,
      descriptionAr:
          'مثبط لمضخة البروتون للحد من إفراز حمض المعدة، يُعالج ارتجاع المريء وقرحة المعدة والالتهابات المعوية وعسر الهضم المرتبط بالحموضة.',
      descriptionEn:
          'Proton pump inhibitor designed for gastroesophageal reflux disease (GERD), erosive esophagitis, and acid-related ulcers.',
      dosageUsageAr:
          'قرص واحد صباحاً قبل الإفطار بساعة على معدة خالية يبلع كاملاً دون مضغ أو سحق.',
      dosageUsageEn:
          'One tablet daily at least 1 hour before breakfast on an empty stomach. Swallow whole without crushing.',
      pharmacistTipAr:
          'السر في فعالية نيكسيوم أن تأخذه على الريق قبل الإفطار بنصف ساعة إلى ساعة كاملة مع كوب ماء، وماتكسرش القرص عشان غلافه المعوي الحامي.',
      pharmacistTipEn:
          'Take fasting 30-60 minutes before breakfast with plain water. Swallow intact to preserve its protective acid-resistant coat.',
      precautionsAr:
          'قد يتداخل مع امتصاص الكالسيوم والمغنيسيوم عند الاستخدام لفترات طويلة تزيد عن عام دون متابعة.',
      precautionsEn:
          'Prolonged administration over one year may require periodic serum magnesium and bone mineral density surveillance.',
    ),
    const Medicine(
      id: 'med-06',
      nameAr: 'أنتودين 40 مجم',
      nameEn: 'Antodine 40mg',
      moleculeAr: 'فاموتيدين',
      moleculeEn: 'Famotidine',
      dosage: '40 mg',
      packInfoAr: '30 قرص مغلف',
      packInfoEn: '30 Film-coated Tablets',
      manufacturer: 'Amoun Pharmaceuticals',
      categorySlug: 'chronic',
      price: 28.50,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=800',
      descriptionAr:
          'مضاد لمستقبلات الهيستامين H2 سريع المفعول، يقلل إفراز حمض المعدة ويقضي على الحرقة وحموضة المعدة الليلية المزعجة وقرحة الإثني عشر.',
      descriptionEn:
          'Histamine H2-receptor antagonist that rapidly suppresses basal and nocturnal gastric acid secretion.',
      dosageUsageAr:
          'قرص واحد قبل النوم مباشرة أو قبل وجبة العشاء بنصف ساعة.',
      dosageUsageEn:
          'One tablet once daily at bedtime or 30 minutes before heavy evening meals.',
      pharmacistTipAr:
          'خيار رائع وسريع لو كانت الحموضة بتصحيك من النوم بالليل. خده قبل النوم بساعة وارفع رأسك قليلاً بمخدة مريحة لنوم هادئ بدون ارتجاع.',
      pharmacistTipEn:
          'Exceptional for nocturnal acid breakthrough. Take 1 hour before bed and keep your head slightly elevated for restful sleep.',
      precautionsAr:
          'يُراعى تعديل الجرعة لمرضى القصور الكلوي. استشر الصيدلي إذا استمرت الأعراض لأكثر من أسبوعين متواصلين.',
      precautionsEn:
          'Dosage adjustment indicated in moderate-to-severe renal impairment. Consult pharmacist if symptoms persist beyond 2 weeks.',
    ),
    const Medicine(
      id: 'med-07-colona',
      nameAr: 'كولونا أقراص للقولون العصبي',
      nameEn: 'Colona Tablets for IBS',
      moleculeAr: 'كلوفيبريوم 20 مجم + سولبيريد 25 مجم',
      moleculeEn: 'Clidinium Bromide 2.5mg + Sulpiride 25mg',
      dosage: 'Dual Relief Formula',
      packInfoAr: '30 قرص مغلف لتهدئة القولون',
      packInfoEn: '30 Anti-spasmodic & Anxiolytic Tablets',
      manufacturer: 'Rameda Pharmaceuticals',
      categorySlug: 'chronic',
      price: 38.50,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'العلاج المعتمد لتهدئة القولون العصبي، المغص، والانتفاخ، وعسر الهضم المرتبط بالتوتر والقلق النفسي بتركيبة مزدوجة الفعالية ترخي العضلات المتقلصة.',
      descriptionEn:
          'Dual-action antispasmodic and neuromodulator indicated for irritable bowel syndrome (IBS), psychogenic colonic spasm, and abdominal bloating.',
      dosageUsageAr:
          'قرص واحد 3 إلى 4 مرات يومياً قبل الوجبات بـ 20 دقيقة مع كوب ماء.',
      dosageUsageEn:
          'One tablet 3-4 times daily 20 minutes prior to meals with water.',
      pharmacistTipAr:
          'خده قبل الأكل بثلث ساعة مع كوب ماء؛ يعمل على استرخاء عضلات القولون ويمنع تشنجات البطن بعد الطعام بشكل ممتاز.',
      pharmacistTipEn:
          'Take 20 minutes prior to eating to allow active agents to relax intestinal smooth muscle before digestive stimulation.',
      precautionsAr:
          'قد يسبب شعوراً خفيفاً بالنعاس لدى بعض الأشخاص، ويُراعى استشارة الصيدلي لمرضى المياه الزرقاء (الجلوكوما) وتضخم البروستاتا.',
      precautionsEn:
          'May induce mild drowsiness. Contraindicated in narrow-angle glaucoma and prostatic hypertrophy.',
    ),
    const Medicine(
      id: 'med-08-coli-urinal',
      nameAr: 'فوار كولي يورينال 60 جم',
      nameEn: 'Coli-Urinal Effervescent 60g',
      moleculeAr: 'سترات البيبرازين + هكسامين + خلين',
      moleculeEn: 'Piperazine Citrate + Hexamine + Khellin',
      dosage: 'Urinary Antiseptic & Antispasmodic',
      packInfoAr: 'عبوة فوار 60 جم لأملاح ومغص الكلى',
      packInfoEn: '60g Effervescent Granules Bottle',
      manufacturer: 'شركة مصر للمستحضرات الطبية',
      categorySlug: 'chronic',
      price: 21.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ العبوة محكمة الغلق أقل من 25 درجة مئوية',
      tempConditionEn: 'Keep bottle tightly closed below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1585435557343-3b092031a831?w=800',
      descriptionAr:
          'الفوار الأشهر لتطهير المسالك البولية، إذابة أملاح اليورات وحصوات الكلى، وتسكين تقلصات الحالب والمغص الكلوي بفضل مستخلص الخلين الطبيعي الموسع للحالب.',
      descriptionEn:
          'Time-tested urinary antiseptic and ureteral antispasmodic granule formulation to dissolve urate crystals and alleviate renal colic.',
      dosageUsageAr:
          'ملعقة صغيرة في نصف كوب ماء 3 مرات يومياً بعد الوجبات وهو في حالة فوران.',
      dosageUsageEn:
          'One teaspoon in half a glass of water 3 times daily post-meals while effervescing.',
      pharmacistTipAr:
          'اشرب كوباً كبيراً إضافياً من الماء بعد الفوار؛ فكثرة الماء هي العامل الحاسم في طرد الأملاح والحصوات وغسيل الكلى بصورة طبيعية.',
      pharmacistTipEn:
          'Drink an extra large glass of plain water after each dose; copious hydration is vital to flush dissolved crystals through urinary pathways.',
      precautionsAr:
          'يُمنع لمرضى الفشل الكلوي الحاد وقصور الكبد الشديد والحوامل.',
      precautionsEn:
          'Contraindicated in acute renal failure, severe hepatic impairment, and pregnancy.',
    ),

    // ==========================================
    // 2. مسكنات الألم ونزلات البرد والرعاية الحادة (PAIN & ACUTE RELIEF)
    // ==========================================
    const Medicine(
      id: 'med-07',
      nameAr: 'بنادول إكسترا',
      nameEn: 'Panadol Extra',
      moleculeAr: 'باراسيتامول 500 مجم + كافيين 65 مجم',
      moleculeEn: 'Paracetamol 500mg + Caffeine 65mg',
      dosage: '500 mg / 65 mg',
      packInfoAr: '24 قرص سريع المفعول',
      packInfoEn: '24 Fast Relief Caplets',
      manufacturer: 'Haleon / GSK',
      categorySlug: 'pain',
      price: 36.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: AppConstants.panadolImgUrl,
      descriptionAr:
          'مسكن فعال للآلام الشديدة وخافض للحرارة، معزز بالكافيين لتسريع الامتصاص وتسكين الصداع النصفي وآلام المفاصل والأسنان.',
      descriptionEn:
          'Dual-action analgesic combining paracetamol with caffeine for enhanced relief of tough headaches, toothaches, and fever.',
      dosageUsageAr:
          '1-2 قرص كل 4-6 ساعات حسب الحاجة. لا تتجاوز 8 أقراص خلال 24 ساعة.',
      dosageUsageEn:
          '1-2 caplets every 4-6 hours as required. Do not exceed 8 caplets within any 24-hour period.',
      pharmacistTipAr:
          'الكافيين يسرع تسكين الصداع بنسبة 30%! تجنب تناوله قبل النوم مباشرة عشان مايسببلكش أرق، وبلاش تخلطه مع أدوية برد تانية فيها باراسيتامول.',
      pharmacistTipEn:
          'Caffeine speeds analgesia by ~30%. Avoid taking right before sleep to prevent insomnia. Do not combine with other paracetamol products.',
      precautionsAr:
          'لا تتناول أدوية أخرى تحتوي على الباراسيتامول في نفس الوقت تجنباً لجرعة زائدة على الكبد.',
      precautionsEn:
          'Do not combine with other paracetamol-containing products. Avoid excessive dietary caffeine intake.',
    ),
    const Medicine(
      id: 'med-08',
      nameAr: 'كاتافلام 50 مجم',
      nameEn: 'Cataflam 50mg',
      moleculeAr: 'ديكلوفيناك بوتاسيوم',
      moleculeEn: 'Diclofenac Potassium',
      dosage: '50 mg',
      packInfoAr: '20 قرص مغلف سريع المفعول',
      packInfoEn: '20 Fast-acting Coated Tablets',
      manufacturer: 'Novartis',
      categorySlug: 'pain',
      price: 45.00,
      oldPrice: 50.00,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'مسكن فائق السرعة ومضاد للالتهاب يبدأ مفعوله خلال 15 دقيقة فقط، مثالي لآلام الأسنان الحادة، الصداع، آلام الروماتيزم، والمغص.',
      descriptionEn:
          'Potent fast-dissolving non-steroidal anti-inflammatory (NSAID) providing rapid onset relief for dental pain, migraines, and musculoskeletal trauma.',
      dosageUsageAr:
          'قرص واحد مرتين إلى 3 مرات يومياً بعد الوجبات مباشرة مع كوب ماء كبير.',
      dosageUsageEn:
          '1 tablet 2 to 3 times daily immediately after meals with a large cup of water.',
      pharmacistTipAr:
          'سر مفعول الكاتافلام الصاروخي هو ملح البوتاسيوم سريع الامتصاص! خده دايماً بعد الأكل مباشرة ومع كوباية مياه مليانة لحماية جدار معدتك.',
      pharmacistTipEn:
          'Potassium salt ensures rapid dissolution within 15 min. Always take immediately after food with water to safeguard stomach.',
      precautionsAr:
          'يُمنع لمرضى قرحة المعدة والقصور الكلوي الشديد ومرضى حساسية الأسبرين وأمراض القلب غير المستقرة.',
      precautionsEn:
          'Contraindicated in active peptic ulcer, severe renal or cardiac impairment, and aspirin-induced asthma.',
    ),
    const Medicine(
      id: 'med-09',
      nameAr: 'بروفين 400 مجم',
      nameEn: 'Brufen 400mg',
      moleculeAr: 'إيبوبروفين',
      moleculeEn: 'Ibuprofen',
      dosage: '400 mg',
      packInfoAr: '30 قرص مغلف',
      packInfoEn: '30 Film-coated Tablets',
      manufacturer: 'Abbott',
      categorySlug: 'pain',
      price: 39.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'مضاد التهاب ومسكن آمن وشائع لتخفيف آلام المفاصل، الصداع، آلام الدورة الشهرية، آلام العضلات وتكسير الجسم المصاحب للإنفلونزا.',
      descriptionEn:
          'Trusted anti-inflammatory and antipyretic caplet providing balanced pain relief for joint inflammation, dysmenorrhea, and body aches.',
      dosageUsageAr:
          'قرص واحد 3 مرات يومياً بعد الوجبات مع كوب ماء أو حليب.',
      dosageUsageEn:
          '1 tablet 3 times daily after meals with water or milk.',
      pharmacistTipAr:
          'مسكن معتمد وممتاز لآلام العظام والمفاصل ونزلات البرد المصحوبة بتكسير في الجسم، ويفضل شرب كوب حليب أو تناول طعام قبله لحماية المعدة.',
      pharmacistTipEn:
          'Reliable option for musculoskeletal aches and feverish flu. Take with a snack or glass of milk to maximize stomach comfort.',
      precautionsAr:
          'تجنب تناوله على معدة فارغة. لا يُنصح به لمرضى الربو الشعبي الحساسين للمسكنات أو مرضى قرحة المعدة النشطة.',
      precautionsEn:
          'Avoid taking on an empty stomach. Not recommended for patients with NSAID-sensitive asthma or active peptic ulcer.',
    ),
    const Medicine(
      id: 'med-10',
      nameAr: 'كونجستال أقراص',
      nameEn: 'Congestal Tablets',
      moleculeAr: 'باراسيتامول 650 مجم + كلورفينيرامين 4 مجم + سودوإيفيدرين 60 مجم',
      moleculeEn: 'Paracetamol 650mg + Chlorpheniramine 4mg + Pseudoephedrine 60mg',
      dosage: 'Triple Formula',
      packInfoAr: '20 قرص لنزلات البرد',
      packInfoEn: '20 Cold & Flu Tablets',
      manufacturer: 'Sigma Pharmaceuticals',
      categorySlug: 'pain',
      price: 31.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'العلاج الشامل والمتكامل لجميع أعراض نزلات البرد والإنفلونزا؛ يقضي على انسداد الأنف، الصداع، الرشح، العطس، وتكسير الجسم وحرارة الحمى.',
      descriptionEn:
          'Complete multi-symptom cold and flu relief addressing nasal congestion, sinus pressure, fever, headache, sneezing, and runny nose.',
      dosageUsageAr:
          'قرص واحد كل 8 ساعات بعد الأكل مع كوب ماء كامل.',
      dosageUsageEn:
          'One tablet every 8 hours post-meal with a full glass of water.',
      pharmacistTipAr:
          'يحتوي على مضاد حساسية يساعد على الاسترخاء والنوم الهادئ، لذا فإن قرص المساء سيمنحك نوماً عميقاً ومريحاً يسرع الشفاء بإذن الله.',
      pharmacistTipEn:
          'Contains an antihistamine component that promotes restorative rest. Evening dose helps clear airways for uninterrupted sleep.',
      precautionsAr:
          'يحتوي على سودوإيفيدرين القابض للأوعية، لذا يجب استشارة الصيدلي أولاً لمرضى الضغط المرتفع وأمراض القلب وتضخم البروستاتا.',
      precautionsEn:
          'Contains pseudoephedrine. Consult pharmacist if having uncontrolled hypertension, cardiac arrhythmia, or prostatic hypertrophy.',
    ),
    const Medicine(
      id: 'med-11',
      nameAr: 'أنتينال 200 مجم',
      nameEn: 'Antinal 200mg',
      moleculeAr: 'نيفوروكسازيد',
      moleculeEn: 'Nifuroxazide',
      dosage: '200 mg',
      packInfoAr: '24 كبسولة مطهر معوي',
      packInfoEn: '24 Intestinal Antiseptic Capsules',
      manufacturer: 'Amoun Pharmaceuticals',
      categorySlug: 'pain',
      price: 26.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'مطهر معوي واسع المجال لعلاج النزلات المعوية والإسهال الحاد الناتج عن البكتيريا الضارة، آمن جداً ولا يمتص إلى مجرى الدم العام.',
      descriptionEn:
          'Non-systemic broad-spectrum intestinal antiseptic indicated for acute bacterial diarrhea, gastroenteritis, and colitis.',
      dosageUsageAr:
          'كبسولة واحدة 4 مرات يومياً (كل 6 ساعات) قبل أو بعد الطعام مع كوب ماء.',
      dosageUsageEn:
          '1 capsule 4 times daily (every 6 hours) before or after meals with water.',
      pharmacistTipAr:
          'مفعوله موضعي داخل تجويف الأمعاء فقط دون أي امتصاص في الدم! استمر عليه 3 أيام متتالية حتى لو توقف الإسهال، واشرب سوائل دافئة لتعويض الفاقد.',
      pharmacistTipEn:
          'Acts locally in the bowel lumen without systemic absorption. Complete a 3-day course and maintain oral hydration fluids.',
      precautionsAr:
          'إذا استمر الإسهال مصحوباً بارتفاع شديد في الحرارة أو دم لأكثر من 48 ساعة يجب مراجعة الطبيب لعمل الفحوصات اللازمة.',
      precautionsEn:
          'If diarrhea persists beyond 48 hours or is accompanied by high fever or bloody stools, consult a physician promptly.',
    ),
    const Medicine(
      id: 'med-12',
      nameAr: 'أوتريفين بخاخ للبالغين 0.1%',
      nameEn: 'Otrivin Adult Nasal Spray',
      moleculeAr: 'زيلوميتازولين هيدروكلوريد 0.1%',
      moleculeEn: 'Xylometazoline Hydrochloride 0.1%',
      dosage: '0.1%',
      packInfoAr: 'زجاجة بخاخ أنفي 10 مل',
      packInfoEn: '10ml Metered Dose Nasal Spray',
      manufacturer: 'Haleon / GSK',
      categorySlug: 'pain',
      price: 22.50,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'بخاخ سريع المفعول يعمل في أقل من دقيقتين على إزالة احتقان وانسداد الأنف والجيوب الأنفية ويستمر مفعوله حتى 10 ساعات متواصلة.',
      descriptionEn:
          'Fast-acting sympathomimetic nasal decongestant relieving sinus congestion and blocked nasal passages in 2 minutes for up to 10 hours.',
      dosageUsageAr:
          'بخة واحدة في كل فتحة أنف مرتين إلى 3 مرات يومياً عند اللزوم.',
      dosageUsageEn:
          'One spray into each nostril 2 to 3 times daily as required.',
      pharmacistTipAr:
          'سريعة جداً في فتح التنفس والتخلص من خنقة الجيوب الأنفية، لكن التحذير الذهبي: لا تستخدمها لأكثر من 5 أيام متتالية لتجنب انسداد الأنف الارتدادي.',
      pharmacistTipEn:
          'Rapidly unblocks nasal airways. Crucial tip: strictly limit usage to 5 consecutive days to avoid rebound congestion (rhinitis medicamentosa).',
      precautionsAr:
          'لا يُستخدم للأطفال دون سن 12 عاماً (يُستخدم لهم أوتريفين أطفال أو سالين). لا تتجاوز 3 مرات يومياً.',
      precautionsEn:
          'Not suitable for children under 12 years. Do not exceed 3 applications per day per nostril.',
    ),
    const Medicine(
      id: 'med-13-augmentin',
      nameAr: 'أوجمنتين 1 جم أقراص',
      nameEn: 'Augmentin 1g Tablets',
      moleculeAr: 'أموكسيسيلين 875 مجم + حمض الكلافولانيك 125 مجم',
      moleculeEn: 'Amoxicillin 875mg + Clavulanic Acid 125mg',
      dosage: '1000 mg (1g)',
      packInfoAr: '14 قرص مغلف واسع المجال',
      packInfoEn: '14 Film-coated Broad-spectrum Tablets',
      manufacturer: 'GSK / GlaxoSmithKline',
      categorySlug: 'pain',
      price: 135.00,
      oldPrice: 145.00,
      isRxRequired: true,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية في مكان جاف ومحكم الغلق',
      tempConditionEn: 'Store below 25°C in a dry place',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'المضاد الحيوي واسع المجال الأكثر استخداماً؛ يقضي على البكتيريا المقاومة في التهابات الجهاز التنفسي، اللوزتين، الجيوب الأنفية، التهابات الأسنان، والمسالك البولية.',
      descriptionEn:
          'Broad-spectrum bactericidal penicillin enhanced with beta-lactamase inhibitor clavulanate for respiratory, ENT, dental, and urogenital infections.',
      dosageUsageAr:
          'قرص واحد كل 12 ساعة في أول لقمة من وجبة الطعام مع كوب ماء كبير.',
      dosageUsageEn:
          'One tablet every 12 hours at the start of a substantive meal with water.',
      pharmacistTipAr:
          'خده دايماً في أول لقمة من الأكل لزيادة امتصاصه وحماية معدتك تماماً من أي مغص، واكمل الكورس كاملاً حتى لو شعرت بتحسن مبكر لضمان الشفاء التام.',
      pharmacistTipEn:
          'Administer at the start of a meal to optimize absorption and eliminate gastrointestinal intolerance. Always finish the prescribed duration.',
      precautionsAr:
          'يُمنع منعاً باتاً لمن يعانون من حساسية البنسلين ومشتقاته. استشر الطبيب أو الصيدلي فوراً عند ظهور أي طفح جلدي.',
      precautionsEn:
          'Strictly contraindicated in penicillin hypersensitivity and history of amoxicillin-associated jaundice.',
    ),
    const Medicine(
      id: 'med-14-flagyl',
      nameAr: 'فلاجيل 500 مجم أقراص',
      nameEn: 'Flagyl 500mg Tablets',
      moleculeAr: 'ميترونيدازول 500 مجم',
      moleculeEn: 'Metronidazole 500mg',
      dosage: '500 mg',
      packInfoAr: '20 قرص مغلف مطهر ومضاد للطفيليات',
      packInfoEn: '20 Film-coated Anti-parasitic Tablets',
      manufacturer: 'Sanofi Aventis',
      categorySlug: 'pain',
      price: 27.00,
      oldPrice: null,
      isRxRequired: true,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'مضاد حيوي ومطهر قوي للبكتيريا اللاهوائية والطفيليات، يعالج نزلات الأميبا والجيارديا المعوية، خراج الأسنان والتهابات اللثة، ومشاكل الجهاز الهضمي.',
      descriptionEn:
          'Antiprotozoal and anaerobic antimicrobial indicated for amoebiasis, giardiasis, dental abscesses, and anaerobic abdominal infections.',
      dosageUsageAr:
          'قرص واحد 3 مرات يومياً بعد الوجبات مباشرة مع كوب ماء لمدة 5 إلى 7 أيام.',
      dosageUsageEn:
          '1 tablet 3 times daily post-meals with water for 5-7 consecutive days.',
      pharmacistTipAr:
          'قد يترك طعماً معدنياً خفيفاً بالفم وهذا طبيعي تماماً، والأهم: تجنب المشروبات الغازية أو الكحولية نهائياً أثناء العلاج لتجنب الغثيان والمغص.',
      pharmacistTipEn:
          'Harmless metallic taste is common. Strictly avoid alcohol or related carbonated irritants during therapy to avoid disulfiram-like reactions.',
      precautionsAr:
          'لا يُستخدم في الشهور الثلاثة الأولى من الحمل. تجنب تكرار الجرعة دون استشارة الصيدلي.',
      precautionsEn:
          'Contraindicated in the first trimester of pregnancy. Avoid unprescribed prolonged re-administration.',
    ),
    const Medicine(
      id: 'med-15-alphintern',
      nameAr: 'ألفينترن أقراص مضاد للالتهاب والتورم',
      nameEn: 'Alphintern Anti-inflammatory Tablets',
      moleculeAr: 'كيموتريبسين 300 مجم + تريبسين 300 مجم',
      moleculeEn: 'Chymotrypsin 300 U + Trypsin 300 U',
      dosage: 'Enzyme Complex',
      packInfoAr: '30 قرص معوي لعلاج التورم والارتشاح',
      packInfoEn: '30 Enteric-coated Anti-edematous Tablets',
      manufacturer: 'Amoun Pharmaceuticals',
      categorySlug: 'pain',
      price: 54.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=800',
      descriptionAr:
          'مضاد قوي للالتهاب والتورم والارتشاح، يسرع التئام الكدمات والإصابات الرياضية، يعالج التهابات الأسنان واللثة، والشفاء السريع بعد العمليات الجراحية والخلع.',
      descriptionEn:
          'Oral proteolytic enzyme formulation demonstrating anti-inflammatory, anti-edematous, and fibrinolytically accelerating activity post-trauma and surgery.',
      dosageUsageAr:
          'قرص إلى قرصين 3 مرات يومياً قبل الأكل بساعة كاملة على معدة فارغة.',
      dosageUsageEn:
          '1 to 2 tablets 3 times daily 1 hour before meals on an empty stomach.',
      pharmacistTipAr:
          'السر في ألفينترن: لا تأخذه مع الأكل أبداً! يجب تناوله على معدة فارغة تماماً (قبل الأكل بساعة أو بعده بساعتين) حتى تمتص الإنزيمات في الدم ولا تُهضم مع الطعام.',
      pharmacistTipEn:
          'Golden rule: Never take with food! Consume strictly on an empty stomach (1 hour pre-meal) so digestive enzymes are absorbed systemically.',
      precautionsAr:
          'يُبلع القرص كاملاً دون كسر أو مضغ. يُمنع لمرضى اضطرابات تجلط الدم الحادة والنزيف النشط.',
      precautionsEn:
          'Swallow whole without biting. Contraindicated in severe hemorrhagic diathesis or uncontrolled coagulation disorders.',
    ),
    const Medicine(
      id: 'med-16-voltaren-gel',
      nameAr: 'فولتارين إيمولجل 50 جم مسكن موضعي',
      nameEn: 'Voltaren Emulgel 50g Topical Pain Relief',
      moleculeAr: 'ديكلوفيناك داي إيثيل أمين 1.16%',
      moleculeEn: 'Diclofenac Diethylamine 1.16%',
      dosage: '1.16% Emulgel',
      packInfoAr: 'أنبوبة جل 50 جم بتقنية التغلغل السريع',
      packInfoEn: '50g Deep Penetrating Topical Gel Tube',
      manufacturer: 'Haleon / Novartis',
      categorySlug: 'pain',
      price: 42.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
      descriptionAr:
          'مسكن ومضاد التهاب موضعي سريع النفاذ، يعالج آلام الظهر والرقبة، التواء المفاصل، خشونة الركبة، وآلام الروماتيزم والعضلات دون التأثير على المعدة.',
      descriptionEn:
          'Targeted topical non-steroidal anti-inflammatory emulgel providing localized deep pain relief for joint sprains, backache, and osteoarthritis.',
      dosageUsageAr:
          'يدهن موضعياً على المنطقة المصابة 3 إلى 4 مرات يومياً مع التدليك الخفيف.',
      dosageUsageEn:
          'Apply gently to affected area 3-4 times daily and rub in thoroughly.',
      pharmacistTipAr:
          'يتميز بقاعدة إيمولجل التي تجمع بين برودة الجل ونعومة الكريم، دلك به مكان الألم بعد حمام دافئ ليتغلغل بعمق خلال دقائق ويسكن فورياً.',
      pharmacistTipEn:
          'Combines cooling gel with soothing cream emulsion. Apply following a warm shower for enhanced cutaneous vasodilation and absorption.',
      precautionsAr:
          'للاستخدام الظاهري فقط، لا يوضع على الجروح المفتوحة أو الحروق أو الجلد المتشقق. اغسل يديك بعد الدهان.',
      precautionsEn:
          'External cutaneous use only. Avoid open wounds, eyes, and mucous membranes. Wash hands after application.',
    ),
    const Medicine(
      id: 'med-17-prospan',
      nameAr: 'بروسبان شراب للكحة وخلاصة اللبلاب',
      nameEn: 'Prospan Ivy Leaf Cough Syrup 100ml',
      moleculeAr: 'خلاصة أوراق اللبلاب الطبيعية الجافة',
      moleculeEn: 'Dried Ivy Leaf Extract (Hedera Helix)',
      dosage: 'Herbal Mucolytic',
      packInfoAr: 'زجاجة 100 مل بطعم الكرز اللذيذ خالية من السكر',
      packInfoEn: '100ml Sugar-free Natural Cherry Flavored Syrup',
      manufacturer: 'Engelhard Arzneimittel Germany / Marcyrl',
      categorySlug: 'pain',
      price: 55.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'الشراب الطبيعي الآمن عالمياً لعلاج الكحة المصحوبة ببلغم والتهاب الشعب الهوائية؛ يذيب المخاط ويوسع الشعب الهوائية ويسهل التنفس دون أن يسبب النعاس.',
      descriptionEn:
          'Clinically tested natural secretolytic and bronchospasmolytic ivy leaf formulation relieving productive chesty cough without sedation.',
      dosageUsageAr:
          'للكبار: 5 إلى 7.5 مل 3 مرات يومياً. للأطفال (6-12 سنة): 5 مل مرتين يومياً بالمعيار المرفق.',
      dosageUsageEn:
          'Adults: 5-7.5 ml 3 times daily. Children (6-12 yrs): 5 ml twice daily using enclosed measuring cup.',
      pharmacistTipAr:
          'نباتي وآمن تماماً وخالٍ من الكحول والسكر، ممتاز لمرضى السكر والضغط والأطفال، ويساعد في طرد البلغم وتهدئة الصدر بشكل طبيعي ومريح.',
      pharmacistTipEn:
          'Completely sugar-free and non-sedating, safe for hypertensive and diabetic patients. Loosens stubborn bronchial mucus naturally.',
      precautionsAr:
          'رج الزجاجة جيداً قبل كل استخدام. استشر الطبيب إذا استمرت الكحة لأكثر من أسبوع أو صاحبتها حرارة عالية.',
      precautionsEn:
          'Shake well before each dose. Consult physician if cough persists over 7 days or is accompanied by high fever.',
    ),

    // ==========================================
    // 3. فيتامينات ومكملات ومناعة (VITAMINS & IMMUNITY)
    // ==========================================
    const Medicine(
      id: 'med-18',
      nameAr: 'نيوروتون أقراص',
      nameEn: 'Neuroton Tablets',
      moleculeAr: 'فيتامينات ب المركبة (B1, B2, B6, B12) + حمض الفوليك',
      moleculeEn: 'Vitamin B Complex (B1, B2, B6, B12) + Folic Acid',
      dosage: 'High Potency B-Complex',
      packInfoAr: '30 قرص مغلف لصحة الأعصاب',
      packInfoEn: '30 Neurotropic Coated Tablets',
      manufacturer: 'Amoun Pharmaceuticals',
      categorySlug: 'vitamins',
      price: 48.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية في مكان جاف',
      tempConditionEn: 'Store below 25°C in a dry place',
      imageUrl: 'https://images.unsplash.com/photo-1585435557343-3b092031a831?w=800',
      descriptionAr:
          'تركيبة متقدمة لتقوية الجهاز العصبي، وعلاج التهابات وتنميل الأعصاب الطرفية لدى مرضى السكري، وتحسين النشاط البدني والذهني ومقاومة الإجهاد.',
      descriptionEn:
          'Neurotropic B-vitamin formulation essential for nerve regeneration, peripheral neuropathy support in diabetes, and cellular energy synthesis.',
      dosageUsageAr:
          'قرص واحد يومياً بعد وجبة الإفطار مباشرة مع كوب ماء كامل.',
      dosageUsageEn:
          '1 tablet daily immediately after breakfast with a full glass of water.',
      pharmacistTipAr:
          'أفضل وقت لأخذه هو بعد الفطار ليمدك بالنشاط طوال اليوم. ممتاز جداً لمرضى السكر لوقاية أعصاب القدمين واليدين من التنميل والوخز.',
      pharmacistTipEn:
          'Best taken post-breakfast to fuel daily energy. Highly recommended for diabetic patients to protect peripheral nerves from numbness.',
      precautionsAr:
          'آمن جداً. قد يُغير لون البول إلى الأصفر الزاهي مؤقتاً بسبب فيتامين B2 (ريبوفلافين) وهذا أمر طبيعي وغير مقلق تماماً.',
      precautionsEn:
          'Harmless bright yellow urine discoloration may occur due to riboflavin (Vitamin B2 excretion).',
    ),
    const Medicine(
      id: 'med-19',
      nameAr: 'سنتروم مع لوتين',
      nameEn: 'Centrum with Lutein',
      moleculeAr: '26 عنصراً من الفيتامينات والمعادن ومضادات الأكسدة',
      moleculeEn: '26 Essential Vitamins, Minerals & Lutein Antioxidants',
      dosage: 'Complete Multivitamin Formula',
      packInfoAr: '30 قرص متكامل يومي',
      packInfoEn: '30 Complete Daily Tablets',
      manufacturer: 'Pfizer / Haleon',
      categorySlug: 'vitamins',
      price: 165.00,
      oldPrice: 185.00,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية محكم الغلق',
      tempConditionEn: 'Store below 25°C tightly sealed',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'المكمل الغذائي المتكامل لدعم المناعة اليومية، تعزيز طاقة الجسم، الحفاظ على نضارة البشرة وصحة الشعر، ودعم صحة العين بفضل اللوتين الطبيعي.',
      descriptionEn:
          'Comprehensive micronutrient supplement formulated with 26 micronutrients and lutein to promote vitality, immune resilience, and eye health.',
      dosageUsageAr:
          'قرص واحد يومياً بعد وجبة الغداء مباشرة مع كوب ماء.',
      dosageUsageEn:
          '1 tablet daily taken with water immediately following a substantive lunch.',
      pharmacistTipAr:
          'للحصول على أفضل امتصاص للفيتامينات الذائبة بالدهون (A, D, E)، تناوله بعد وجبة غداء رئيسية تحتوي على دهون صحية مثل زيت الزيتون أو المكسرات.',
      pharmacistTipEn:
          'Take with a meal containing healthy dietary fats (e.g. olive oil) to maximize the bioavailability of fat-soluble vitamins A, D, E, and K.',
      precautionsAr:
          'لا تتناول مكملات حديد أو فيتامين A أخرى بجرعات عالية معه في نفس الوقت دون استشارة الصيدلي تجنباً للجرعة الزائدة.',
      precautionsEn:
          'Do not combine with other high-dose vitamin A or iron supplements without clinical consultation.',
    ),
    const Medicine(
      id: 'med-20',
      nameAr: 'فيتاكيد سي فوار 1000 مجم',
      nameEn: 'Vitacid C 1000mg Effervescent',
      moleculeAr: 'فيتامين ج النقي (حمض الأسكوربيك 1000 مجم)',
      moleculeEn: 'Pure Ascorbic Acid (Vitamin C 1000mg)',
      dosage: '1000 mg Effervescent',
      packInfoAr: 'أنبوبة 10 أقراص فوارة بطعم البرتقال الطبيعي',
      packInfoEn: 'Tube of 10 Natural Orange Effervescent Tablets',
      manufacturer: 'CID Pharma',
      categorySlug: 'vitamins',
      price: 21.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ العبوة محكمة الغلق أقل من 25 درجة مئوية',
      tempConditionEn: 'Keep tube tightly closed below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1585435557343-3b092031a831?w=800',
      descriptionAr:
          'فوار منعش عالي التركيز يقوي جهاز المناعة، يعزز تكوين الكولاجين الطبيعي، ويساعد في سرعة التعافي من نزلات البرد والإجهاد البدني.',
      descriptionEn:
          'High-potency effervescent Vitamin C delivering rapid systemic immune defense, antioxidant protection, and collagen synthesis support.',
      dosageUsageAr:
          'قرص فوار واحد يذاب في نصف كوب ماء يومياً بعد وجبة الإفطار أو الغداء.',
      dosageUsageEn:
          'Dissolve 1 effervescent tablet in half a glass of fresh water daily after breakfast or lunch.',
      pharmacistTipAr:
          'اشرب العصير فور انتهاء فوران القرص مباشرة؛ لأن فيتامين C سريع التأكسد عند تركه معرضاً للهواء الجوي، للحصول على كامل الفائدة المناعية.',
      pharmacistTipEn:
          'Drink immediately once fully dissolved; ascorbic acid oxidizes rapidly when exposed to room air, reducing biological activity.',
      precautionsAr:
          'يُنصح بشرب كميات وافرة من الماء خلال اليوم لمنع ترسب أملاح الأوكسالات في الكلى لدى المعرضين لحصوات البول.',
      precautionsEn:
          'Ensure ample fluid hydration throughout the day to mitigate oxalate crystal precipitation in renal stone-formers.',
    ),
    const Medicine(
      id: 'med-21',
      nameAr: 'فيروجلوبين ب12 كبسول',
      nameEn: 'Feroglobin B12',
      moleculeAr: 'حديد عضوي لطيف + زنك + فيتامين ب12 وفيتامين ب6 وحمض الفوليك',
      moleculeEn: 'Gentle Iron + Zinc + Vitamin B12 + B6 + Folic Acid',
      dosage: 'Gentle Iron Complex',
      packInfoAr: '30 كبسولة بطيئة الامتصاص لطيفة على المعدة',
      packInfoEn: '30 Slow-release Gentle Capsules',
      manufacturer: 'Vitabiotics UK / Egypt',
      categorySlug: 'vitamins',
      price: 75.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'مكمل حديد عضوي متطور ولطيف على المعدة، يعالج فقر الدم والأنيميا، ويقضي على الخمول وتساقط الشعر وشحوب الوجه بتركيبة غير مسببة للإمساك.',
      descriptionEn:
          'Gentle iron formula with zinc and B-vitamins designed to optimize hemoglobin formation and reduce fatigue without gastric irritation.',
      dosageUsageAr:
          'كبسولة واحدة يومياً بعد وجبة الغداء بساعة مع كوب ماء أو عصير برتقال.',
      dosageUsageEn:
          '1 capsule daily 1 hour after lunch with a glass of water or fresh orange juice.',
      pharmacistTipAr:
          'تناول الكبسولة مع كوب عصير برتقال فريش لأن فيتامين C يضاعف امتصاص الحديد! وابتعد عن الشاي والقهوة والألبان لساعتين قبل وبعد الكبسولة.',
      pharmacistTipEn:
          'Take with fresh orange juice to double iron absorption via ascorbic acid chelation. Avoid tea, coffee, and milk for 2 hours around dosing.',
      precautionsAr:
          'قد يجعل لون البراز داكناً وهذا تأثير طبيعي تماماً للحديد ولا يدعو لأي قلق على الإطلاق.',
      precautionsEn:
          'Transient harmless darkening of stool is expected with oral iron therapy.',
    ),
    const Medicine(
      id: 'med-22-omega3',
      nameAr: 'أوميجا 3 بلس كبسول',
      nameEn: 'Omega 3 Plus Capsules',
      moleculeAr: 'زيت سمك 1000 مجم + زيت جنين القمح 100 مجم',
      moleculeEn: 'Pure Fish Oil 1000mg + Wheat Germ Oil 100mg',
      dosage: 'High Concentration EPA/DHA',
      packInfoAr: '30 كبسولة رخوة لصحة القلب والذاكرة',
      packInfoEn: '30 Softgel Capsules for Cardio & Brain Health',
      manufacturer: 'SEDICO Pharmaceuticals',
      categorySlug: 'vitamins',
      price: 68.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الحرارة المباشرة',
      tempConditionEn: 'Store below 25°C away from heat',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'مكمل غذائي غني بالأحماض الدهنية الأساسية (EPA و DHA)؛ يعزز صحة القلب والأوعية الدموية، يقوي الذاكرة والتركيز الذهني، ويحافظ على نضارة البشرة وليونة المفاصل.',
      descriptionEn:
          'Premium fish oil complex rich in essential omega-3 polyunsaturated fatty acids and natural Vitamin E to support cardiovascular, cognitive, and joint resilience.',
      dosageUsageAr:
          'كبسولة واحدة إلى كبسولتين يومياً بعد الوجبة الرئيسية مع كوب ماء.',
      dosageUsageEn:
          '1 to 2 capsules daily post-meal swallowed with a full glass of water.',
      pharmacistTipAr:
          'خده بعد وجبة الغداء الدسمة لامتصاص فائق بدون أي طعم سمكي، وزيت جنين القمح المضاف يمنحه فيتامين E الطبيعي كمضاد أكسدة قوي يحمي الخلايا.',
      pharmacistTipEn:
          'Take with your largest meal to facilitate lipid absorption and minimize reflux. Wheat germ oil supplies natural vitamin E antioxidant protection.',
      precautionsAr:
          'يُراعى استشارة الصيدلي لمن يتناولون مسيلات الدم مثل الوارفارين قبل الاستخدام المنتظم.',
      precautionsEn:
          'Caution and clinical surveillance recommended when combined with anticoagulants or antiplatelet agents.',
    ),

    // ==========================================
    // 4. الأمومة ورعاية الطفل (BABY & MOM CARE)
    // ==========================================
    const Medicine(
      id: 'med-23',
      nameAr: 'سودوكريم 125 جم',
      nameEn: 'Sudocrem Healing Cream',
      moleculeAr: 'أكسيد الزنك، لانولين مهدئ، وبنزوات البنزيل',
      moleculeEn: 'Zinc Oxide, Hypoallergenic Lanolin & Benzyl Benzoate',
      dosage: '125 g',
      packInfoAr: 'عبوة مرهم عائلية 125 جم',
      packInfoEn: '125g Protective Barrier Tub',
      manufacturer: 'Teva UK',
      categorySlug: 'mom-baby',
      price: 180.00,
      oldPrice: 195.00,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1512069772995-ec65ed45afd6?w=800',
      descriptionAr:
          'الكريم الطبي الأول عالمياً للوقاية وعلاج التهابات الحفاض عند الرضع، تهدئة تسلخات الجلد، وتخفيف حروق الشمس وتهيج البشرة الحساسة.',
      descriptionEn:
          'Clinically proven barrier soothing cream for diaper dermatitis, eczema, surface wounds, sunburn, and irritated infant skin.',
      dosageUsageAr:
          'يُدهن بلطف بطبقة رقيقة بعد كل غيار حفاض على بشرة نظيفة وجافة تماماً.',
      dosageUsageEn:
          'Apply a thin translucent film after every diaper change onto thoroughly cleansed, dry skin.',
      pharmacistTipAr:
          'السر في سودوكريم هو الكمية! نقطة صغيرة بحجم حبة الحمص وافرديها حتى تصبح طبقة بيضاء شبه شفافة غير مرئية لتكوين حاجز عازل للبلل يحمي طفلك.',
      pharmacistTipEn:
          'Less is more! Apply a pea-sized amount and rub until a translucent protective barrier remains without leaving visible white clumps.',
      precautionsAr:
          'للاستخدام الخارجي فقط. يُحفظ بعيداً عن ملامسة العينين المباشرة أو الأغشية المخاطية.',
      precautionsEn:
          'For external dermal application only. Avoid contact with eyes or deep open lacerations.',
    ),
    const Medicine(
      id: 'med-24',
      nameAr: 'أوتريفين بيبي سالين نقط أنف',
      nameEn: 'Otrivin Baby Saline Drops',
      moleculeAr: 'محلول ملحي متساوي التوتر (كلوريد الصوديوم 0.74%)',
      moleculeEn: 'Isotonic Saline Solution (Sodium Chloride 0.74%)',
      dosage: '0.74% Isotonic',
      packInfoAr: 'قطارة طبية معقمة 15 مل للرضع',
      packInfoEn: '15ml Sterile Pediatric Dropper Bottle',
      manufacturer: 'Haleon / GSK',
      categorySlug: 'mom-baby',
      price: 19.50,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'قطرة محلول ملحي فسيولوجي آمن بنسبة 100% لحديثي الولادة والرضع، ينظف الممرات الأنفية من الإفرازات ويسهل التنفس والرضاعة والنوم الهادئ.',
      descriptionEn:
          'Safe physiological isotonic saline drops designed for newborns and infants to gently loosen and flush mucus for effortless nursing and sleep.',
      dosageUsageAr:
          'نقطتان إلى 3 نقط في كل فتحة أنف قبل كل رضاعة وقبل النوم.',
      dosageUsageEn:
          'Instill 2 to 3 drops into each nostril 10-15 minutes prior to feeding or bedtime.',
      pharmacistTipAr:
          'ضعي النقط لطفلك قبل الرضاعة بـ 10 دقائق لفتح أنفه المسدود؛ لأن الرضيع لا يستطيع الرضاعة وهو يتنفس من فمه. آمنة 100% بدون أي مواد كيميائية.',
      pharmacistTipEn:
          'Administer 10 minutes prior to nursing. Infants are obligate nasal breathers; clearing passages prevents feeding interruptions and distress.',
      precautionsAr:
          'خصصي زجاجة مستقلة لكل طفل لمنع انتقال العدوى بين الإخوة. تخلصي من العبوة بعد شهر من الفتح.',
      precautionsEn:
          'Assign an individual bottle per child to prevent cross-contamination. Discard 30 days after first opening.',
    ),
    const Medicine(
      id: 'med-25',
      nameAr: 'دينتينوكس جل تسنين للرضع',
      nameEn: 'Dentinox Teething Gel',
      moleculeAr: 'ليدوكايين مخفف + سيتيل بيريدينيوم مطهر',
      moleculeEn: 'Lidocaine Hydrochloride + Cetylpyridinium Chloride',
      dosage: 'Teething Gel',
      packInfoAr: 'أنبوبة جل فموي 10 جم خالية من السكر',
      packInfoEn: '10g Sugar-free Soothing Oral Teething Gel',
      manufacturer: 'Dendron Brands UK',
      categorySlug: 'mom-baby',
      price: 42.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1512069772995-ec65ed45afd6?w=800',
      descriptionAr:
          'جل موضعي سريع المفعول ومطهر لتسكين آلام خروج الأسنان والتهاب وتورم لثة الرضع، خالي من السكر ويمنح الطفل نوماً هادئاً وراحة فورية.',
      descriptionEn:
          'Fast-acting soothing antiseptic teething gel specifically formulated to calm painful swollen infant gums during tooth eruption.',
      dosageUsageAr:
          'كمية بحجم حبة البازلاء على طرف إصبع نظيف وتدلك بها لثة الطفل بلطف حتى 3 مرات يومياً.',
      dosageUsageEn:
          'Massage a pea-sized amount gently onto affected sore gums using a clean finger, up to 3 times daily.',
      pharmacistTipAr:
          'ضع الجل على لثة طفلك ودلكها برفق قبل النوم مباشرة أو عندما يبدأ في البكاء وفرك أذنيه بسبب ألم اللثة، وسيهدأ وينام مرتاحاً.',
      pharmacistTipEn:
          'Gently massage sore gum ridges immediately before sleep. Avoid nursing directly after application so medication remains adhered.',
      precautionsAr:
          'لا تتجاوز 6 مرات يومياً، ولا تضعه مباشرة قبل الرضاعة حتى لا يخدر لسان الطفل ويصعب عليه الرضاعة الطبيعية.',
      precautionsEn:
          'Do not exceed recommended frequency. Avoid applying immediately prior to breast- or bottle-feeding.',
    ),
    const Medicine(
      id: 'med-26',
      nameAr: 'سانوسان شامبو وشاور للأطفال 200 مل',
      nameEn: 'Sanosan Baby Bath & Shampoo',
      moleculeAr: 'بروتين الحليب العضوي + خلاصة زيت الزيتون الطبيعي',
      moleculeEn: 'Organic Milk Protein & Natural Olive Oil Extracts',
      dosage: '2-in-1 Baby Wash',
      packInfoAr: 'عبوة 200 مل بتركيبة لا دموع بعد اليوم',
      packInfoEn: '200ml Tear-free Gentle Cleanser',
      manufacturer: 'Mann & Schröder Germany',
      categorySlug: 'mom-baby',
      price: 125.00,
      oldPrice: 140.00,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ في مكان جاف ومعتدل',
      tempConditionEn: 'Store in a cool dry place',
      imageUrl: 'https://images.unsplash.com/photo-1512069772995-ec65ed45afd6?w=800',
      descriptionAr:
          'غسول وشامبو ألماني فائق النقاء للأطفال من اليوم الأول، خفيف على العينين، يحمي بشرة الرضيع الحساسة من الجفاف ويحافظ على توازنها الطبيعي.',
      descriptionEn:
          'German hypoallergenic 2-in-1 bath and hair wash enriched with natural milk protein and organic olive oil to preserve skin moisture barrier.',
      dosageUsageAr:
          'توضع بضع قطرات على إسفنجة مبللة وتدلك بها فروة الرأس والجسم بلطف ثم يشطف بماء دافئ.',
      dosageUsageEn:
          'Dispense a few drops into warm bath water or onto a soft cloth, cleanse head and body gently, and rinse.',
      pharmacistTipAr:
          'بروتين الحليب يشكل غلافاً واقياً على جلد طفلك يحبس الرطوبة، ويترك رائحة نظافة طبيعية ومهدئة تساعد طفلك على الاسترخاء والنوم.',
      pharmacistTipEn:
          'Natural milk protein locks in cutaneous hydration and calms delicate skin, helping your baby relax into a tranquil night sleep.',
      precautionsAr:
          'خالٍ تماماً من الصابون، البارابين، والسيليكون. للاستخدام الخارجي فقط.',
      precautionsEn:
          '100% free from soap, parabens, silicones, and microplastics. Dermal external use only.',
    ),
    const Medicine(
      id: 'med-27-cetal',
      nameAr: 'سيتال نقط للرضع مسكن وخافض للحرارة',
      nameEn: 'Cetal Infant Drops 15ml',
      moleculeAr: 'باراسيتامول نقي 100 مجم / 1 مل',
      moleculeEn: 'Pure Paracetamol 100mg/ml',
      dosage: '100 mg/ml Pediatric Drops',
      packInfoAr: 'زجاجة قطارة معقمة 15 مل بنكهة الفواكه',
      packInfoEn: '15ml Calibrated Dropper Bottle',
      manufacturer: 'شركة إيبيكو (EIPICO)',
      categorySlug: 'mom-baby',
      price: 15.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'خافض الحرارة والمسكن الآمن الأول والمعتمد لحديثي الولادة والرضع، يسكن آلام التطعيمات، التسنين، والتهاب الحلق والبرد بأمان تام وموثوقية عالية.',
      descriptionEn:
          'Pediatric pure paracetamol drops formulated for neonates and infants to alleviate vaccination soreness, fever, and teething discomfort safely.',
      dosageUsageAr:
          'حسب وزن الرضيع (10-15 مجم لكل كجم من وزن الطفل) كل 4 إلى 6 ساعات عند اللزوم بواسطة القطارة المدرجة المرفقة.',
      dosageUsageEn:
          'Weight-based dosing (10-15 mg/kg) administered every 4-6 hours as needed using the enclosed dropper.',
      pharmacistTipAr:
          'أأمن خافض حرارة للرضع من عمر يوم واحد، ممتاز جداً بعد تطعيمات الشهرين والأربعة أشهر لتخفيف سخونة وألم مكان الحقنة، مع وضع كمادات ماء فاتر.',
      pharmacistTipEn:
          'Safest antipyretic from birth. Highly recommended post 2- and 4-month vaccinations to relieve injection tenderness and pyrexia.',
      precautionsAr:
          'لا تتجاوز 4 جرعات في 24 ساعة. استخدم القطارة المرفقة فقط لتحديد الجرعة بدقة حسب وزن الطفل، ولا تخلطه مع أدوية باراسيتامول أخرى.',
      precautionsEn:
          'Do not exceed 4 doses per 24 hours. Use exclusively the provided dropper. Avoid co-administration with other paracetamol products.',
    ),
    const Medicine(
      id: 'med-28-decal',
      nameAr: 'ديكال ب12 شراب لنمو عظام وأسنان الأطفال',
      nameEn: 'Decal B12 Pediatric Syrup 120ml',
      moleculeAr: 'كالسيوم + فيتامين د3 + فيتامين ب12',
      moleculeEn: 'Calcium + Vitamin D3 + Vitamin B12',
      dosage: 'Pediatric Growth Complex',
      packInfoAr: 'زجاجة شراب 120 مل بطعم لذيذ محبب للأطفال',
      packInfoEn: '120ml Palatable Calcium & D3 Syrup',
      manufacturer: 'شركة العامرية للأدوية (Amriya)',
      categorySlug: 'mom-baby',
      price: 18.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'التركيبة الأساسية لنمو وتقوية عظام وأسنان الأطفال، الوقاية من الكساح ولين العظام، ودعم التطور الحركي والمشي المبكر للطفل وحمايته من نقص الكالسيوم.',
      descriptionEn:
          'Balanced pediatric calcium and active Vitamin D3 liquid supplement fortified with cyanocobalamin for skeletal mineralization and motor development.',
      dosageUsageAr:
          'ملعقة صغيرة (5 مل) مرة يومياً بعد وجبة الإفطار أو الغداء.',
      dosageUsageEn:
          'One teaspoon (5 ml) once daily following breakfast or lunch.',
      pharmacistTipAr:
          'طعمه لذيذ ومحبب للأطفال، ويحتوي على فيتامين D3 الضروري لترسيب الكالسيوم داخل العظام والأسنان، ويساعد طفلك على الحبو والمشي بنشاط وقوة.',
      pharmacistTipEn:
          'Tasty pediatric syrup combining calcium with vitamin D3 to ensure bone uptake, facilitating active motor milestones.',
      precautionsAr:
          'رج الزجاجة جيداً قبل الاستعمال. لا تتناول مكملات فيتامين D بجرعات إضافية عالية دون متابعة الطبيب.',
      precautionsEn:
          'Shake well before each dose. Avoid concurrent unmonitored high-dose cholecalciferol supplementation.',
    ),

    // ==========================================
    // 5. صحة البشرة والعناية الطبية والمطهرات (SKIN & DERMA)
    // ==========================================
    const Medicine(
      id: 'med-29',
      nameAr: 'بيبانثين كريم مرطب ومجدد 30 جم',
      nameEn: 'Bepanthen Moisturizing Cream',
      moleculeAr: 'برو-فيتامين ب5 (ديكسبانثينول 5%)',
      moleculeEn: 'Pro-Vitamin B5 (Dexpanthenol 5%)',
      dosage: '5% Dexpanthenol',
      packInfoAr: 'أنبوبة 30 جم كريم سريع الامتصاص',
      packInfoEn: '30g Rapid Absorption Hydrating Tube',
      manufacturer: 'Bayer Germany',
      categorySlug: 'derma',
      price: 90.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
      descriptionAr:
          'كريم طبي مرمم لخلايا الجلد التالفة والمجهدة، يوفر ترطيباً عميقاً وسريعاً للبشرة الجافة، تشققات اليدين، والتهابات ما بعد الليزر والتقشير.',
      descriptionEn:
          'Lightweight medical emulsion rich in Provitamin B5 that accelerates epidermal regeneration and soothes rough, chapped, or post-procedure skin.',
      dosageUsageAr:
          'يوضع بطبقة رقيقة على المنطقة المصابة ويدلك بلطف مرة إلى مرتين يومياً أو عند الحاجة.',
      dosageUsageEn:
          'Apply sparingly once or several times daily as needed and massage gently until absorbed.',
      pharmacistTipAr:
          'كريم خفيف جداً يمتصه الجلد في ثوانٍ دون أي ملمس دهني، رائع لترطيب الوجه واليدين بعد الوضوء والغسيل المتكرر في فصل الشتاء.',
      pharmacistTipEn:
          'Non-greasy rapid-absorbing formula. Excellent for facial and hand barrier replenishment following frequent handwashing.',
      precautionsAr:
          'لا يوضع على الجروح المفتوحة أو الحروق النازفة دون استشارة الطبيب.',
      precautionsEn:
          'For intact or closed healing skin. Do not apply directly onto heavily bleeding or infected lesions.',
    ),
    const Medicine(
      id: 'med-30',
      nameAr: 'ميبو مرهم حروق وجروح 30 جم',
      nameEn: 'Mebo Herbal Ointment',
      moleculeAr: 'بيتا-سيتوستيرول 0.25% في زيت السمسم وشمع العسل',
      moleculeEn: 'Beta-sitosterol 0.25% in Sesame Oil & Beeswax Matrix',
      dosage: '0.25% Herbal Matrix',
      packInfoAr: 'أنبوبة مرهم طبيعي 30 جم',
      packInfoEn: '30g Moist Exposed Burn Ointment',
      manufacturer: 'Julphar Pharmaceuticals',
      categorySlug: 'derma',
      price: 73.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية لمنع سيولة المرهم',
      tempConditionEn: 'Store below 25°C to preserve viscosity',
      imageUrl: 'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800',
      descriptionAr:
          'المرهم الطبيعي الأول عالمياً لعلاج الحروق بمختلف درجاتها، الجروح، الخدوش، وآثار العمليات، يسرع التئام الأنسجة ويمنع تكون الندبات.',
      descriptionEn:
          'Moist exposed burn ointment (MEBO) formulated from natural botanicals to accelerate physiological tissue repair and minimize scar formation.',
      dosageUsageAr:
          'توضع طبقة رقيقة بسمك 1 ملم فوق موضع الحرق أو الجرح من 3 إلى 4 مرات يومياً، ويُفضل تركه مكشوفاً.',
      dosageUsageEn:
          'Apply a thin 1mm layer over the wound surface 3 to 4 times daily, keeping the area exposed if feasible.',
      pharmacistTipAr:
          'تسكينه فوري لحرارة وألم الحروق من أول دقيقة! احتفظ به دائماً في صيدلية بيتك، وافرده برقة شديدة دون تدليك قوي لموضع الحرق لسرعة الالتئام.',
      pharmacistTipEn:
          'Provides prompt cooling relief from initial burn pain. Apply gently without friction; keep a tube in every household first-aid kit.',
      precautionsAr:
          'رائحته المميزة ناتجة عن زيت السمسم الطبيعي المركز. احفظه في درجة حرارة باردة حتى لا يسيل.',
      precautionsEn:
          'Sesame oil aroma is natural and expected. Keep stored cool below 25°C to maintain uniform consistency.',
    ),
    const Medicine(
      id: 'med-31',
      nameAr: 'سيرافي كريم مرطب للبشرة 340 جم',
      nameEn: 'CeraVe Moisturizing Cream',
      moleculeAr: '3 سيراميدات أساسية + حمض الهيالورونيك',
      moleculeEn: '3 Essential Ceramides + Hyaluronic Acid',
      dosage: '340 g',
      packInfoAr: 'عبوة كريم غنية 340 جم مع تقنية MVE',
      packInfoEn: '340g Rich Jar with MVE Delivery Technology',
      manufacturer: 'L\'Oréal Dermatological Beauty',
      categorySlug: 'derma',
      price: 240.00,
      oldPrice: 265.00,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ في مكان جاف ومعتدل',
      tempConditionEn: 'Store in a cool, dry place',
      imageUrl: AppConstants.ceraveImgUrl,
      descriptionAr:
          'كريم طبي مرمم للحاجز الطبيعي للبشرة الجافة إلى شديدة الجفاف، يوفر ترطيباً مستمراً لمدة 24 ساعة دون انسداد المسام بفضل السيراميدات الثلاثية.',
      descriptionEn:
          'Dermatologist-developed barrier-restoring cream for dry to very dry skin, providing sustained 24-hour hydration with 3 essential ceramides.',
      dosageUsageAr:
          'يوضع بسخاء على بشرة نظيفة وجافة صباحاً ومساءً أو حسب حاجة البشرة.',
      dosageUsageEn:
          'Apply liberally to cleansed, towel-dried skin in the morning and evening or whenever dryness recurs.',
      pharmacistTipAr:
          'ضعيه على بشرة مندية بالماء بعد الاستحمام مباشرة؛ فحجم جزيئات حمض الهيالورونيك والسيراميد سيحبس الماء داخل خلايا الجلد ليوم كامل!',
      pharmacistTipEn:
          'Apply immediately onto slightly damp skin post-shower; hyaluronic acid locks ambient moisture into skin cells for 24-hour dewiness.',
      precautionsAr:
          'للاستخدام الخارجي فقط. يُحفظ بعيداً عن ملامسة العينين المباشرة.',
      precautionsEn:
          'For external dermal application only. Avoid direct contact with ocular tissues.',
    ),
    const Medicine(
      id: 'med-32',
      nameAr: 'بانثينول كريم مرطب 50 جم',
      nameEn: 'Panthenol Cream 2%',
      moleculeAr: 'ديكسبانثينول نقي 2%',
      moleculeEn: 'Pure Dexpanthenol 2%',
      dosage: '2% Cream',
      packInfoAr: 'أنبوبة كريم طبي 50 جم',
      packInfoEn: '50g Egyptian Medical Cream Tube',
      manufacturer: 'شركة النيل للأدوية والصناعات الكيماوية',
      categorySlug: 'derma',
      price: 25.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
      descriptionAr:
          'المستحضر المفضل لكل بيت مصري؛ كريم ترطيب فائق الجودة يجدد خلايا الجلد، يلطف حروق الشمس، ويعالج تشققات الكعبين والكوعين وخشونة الجلد.',
      descriptionEn:
          'Trusted Egyptian household classic cream providing deep skin barrier renewal, soothing sunburn, and repairing cracked heels and dry elbows.',
      dosageUsageAr:
          'يدهن موضعياً على الجلد من مرتين إلى 3 مرات يومياً مع التدليك الخفيف.',
      dosageUsageEn:
          'Apply topically to clean skin 2-3 times daily with gentle circular massaging.',
      pharmacistTipAr:
          'منتج مصري أصيل عالي الكفاءة واقتصادي جداً! ممتاز للترطيب اليومي لليدين والوجه قبل النوم ولعلاج خشونة الكعبين في الشتاء بعد نقع القدمين.',
      pharmacistTipEn:
          'An authentic, highly cost-effective Egyptian staple. Outstanding for nightly hand moisturization and smoothing winter heel fissures.',
      precautionsAr:
          'مخصص للاستخدام الظاهري فقط، آمن تماماً ولا يسبب أي حساسية.',
      precautionsEn:
          'Topical external use only. Hypoallergenic and well-tolerated.',
    ),
    const Medicine(
      id: 'med-33-fucidin',
      nameAr: 'كريم فيوسيدين مضاد حيوي موضعي 15 جم',
      nameEn: 'Fucidin Cream 2% Topical Antibiotic 15g',
      moleculeAr: 'حمض الفوسيديك النقي 2%',
      moleculeEn: 'Fusidic Acid 2%',
      dosage: '2% Topical Cream',
      packInfoAr: 'أنبوبة كريم 15 جم لعلاج العدوى الجلدية والدمامل',
      packInfoEn: '15g Antibacterial Dermal Cream Tube',
      manufacturer: 'LEO Pharma Denmark / Egypt',
      categorySlug: 'derma',
      price: 43.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1515377905703-c4788e51af15?w=800',
      descriptionAr:
          'المضاد الحيوي الموضعي الأكثر أماناً وفاعلية لعلاج حب الشباب الملتهب، الدمامل، التهابات بصيلات الشعر، والجروح والخدوش المعرضة للتلوث البكتيري.',
      descriptionEn:
          'High-penetration narrow-spectrum topical antibiotic specifically targeting staphylococcal and streptococcal cutaneous infections and impetigo.',
      dosageUsageAr:
          'توضع طبقة رقيقة على موضع العدوى مرتين إلى 3 مرات يومياً بعد تنظيف وتجفيف الجلد برفق.',
      dosageUsageEn:
          'Apply a thin film to the affected skin 2 to 3 times daily following gentle cleansing.',
      pharmacistTipAr:
          'يتميز بقوام خفيف وسريع الامتصاص وغير مرئي؛ ممتاز للوجه ومناطق الحبوب بعد الغسول المناسب، ولا يترك أي أثر دهني على البشرة.',
      pharmacistTipEn:
          'Vanishing cream base absorbs quickly without shiny residue. Ideal for facial blemishes and folliculitis post-cleansing.',
      precautionsAr:
          'للاستخدام الموضعي فقط. تجنب ملامسة العينين، وتجنب استخدامه دون داعٍ أو لفترات تزيد عن 10 أيام منعاً للمقاومة البكتيرية.',
      precautionsEn:
          'Topical use only. Avoid contact with eyes. Limit treatment course to 7-10 days to prevent antimicrobial resistance.',
    ),
    const Medicine(
      id: 'med-34-betadine',
      nameAr: 'محلول بيتادين مطهر جروح 120 مل',
      nameEn: 'Betadine Antiseptic Solution 10% 120ml',
      moleculeAr: 'بوفيدون أيودين 10%',
      moleculeEn: 'Povidone Iodine 10%',
      dosage: '10% Topical Solution',
      packInfoAr: 'زجاجة محلول مطهر ومعقم 120 مل للإسعافات الأولية',
      packInfoEn: '120ml Antiseptic Microbicide Solution',
      manufacturer: 'شركة النيل / بترخيص من موندي فارما',
      categorySlug: 'derma',
      price: 35.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الشمس المباشرة',
      tempConditionEn: 'Store below 25°C protected from direct sunlight',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'المطهر الذهبي الأول للإسعافات الأولية وتطهير الجروح، الخدوش، الحروق البسيطة، وتعقيم الجلد والعمليات الصغرى؛ يقضي على البكتيريا والفطريات والفيروسات فوراً.',
      descriptionEn:
          'Gold-standard broad-spectrum microbicidal topical antiseptic destroying gram-positive and gram-negative bacteria, fungi, and viruses upon contact.',
      dosageUsageAr:
          'يوضع مباشرة بقطنة طبية معقمة على الجرح أو مكان الإصابة مرة إلى مرتين يومياً.',
      dosageUsageEn:
          'Apply directly to wounds, cuts, or abrasions using a sterile cotton pad once or twice daily.',
      pharmacistTipAr:
          'يقضي على 99.9% من الجراثيم والميكروبات فوراً، ولا يسبب وخزاً أو حرقاناً شديداً مثل الكحول المباشر، وهو العنصر الأول في أي حقيبة إسعافات أولية منزلية.',
      pharmacistTipEn:
          'Eliminates pathogens instantly without the severe stinging pain of pure alcohol. An indispensable foundation of home first-aid supplies.',
      precautionsAr:
          'لا يُستخدم لمن يعانون من حساسية اليود أو اضطرابات الغدة الدرقية الشديدة على مساحات واسعة من الجلد.',
      precautionsEn:
          'Do not apply over extensive body areas in patients with thyroid dysfunction or known iodine sensitivity.',
    ),

    // ==========================================
    // 6. أجهزة ومستلزمات طبية (MEDICAL DEVICES)
    // ==========================================
    const Medicine(
      id: 'med-35',
      nameAr: 'جهاز قياس السكر أكيو-تشيك إنستانت',
      nameEn: 'Accu-Chek Instant Blood Glucose Meter Kit',
      moleculeAr: 'مستشعر إلكتروني رقمي مع تقنية البلوتوث ومؤشر الألوان',
      moleculeEn: 'Digital Wireless Biosensor with Target Range Indicator',
      dosage: '1 Kit',
      packInfoAr: 'جهاز قياس + قلم شكاعة + 10 شرائط اختبار + حافظة فاخرة',
      packInfoEn: 'Meter + Softclix Lancing Device + 10 Test Strips + Case',
      manufacturer: 'Roche Diabetes Care Germany',
      categorySlug: 'devices',
      price: 320.00,
      oldPrice: 350.00,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'يحفظ بين 4° و 30 درجة مئوية',
      tempConditionEn: 'Store between 4°C and 30°C',
      imageUrl: AppConstants.accuChekImgUrl,
      descriptionAr:
          'أدق جهاز قياس سكر منزلي في العالم؛ شاشة عريضة مضيئة، مؤشر ألوان يوضح فوراً ما إذا كانت نتيجتك (طبيعية، منخفضة، أو مرتفعة) خلال 4 ثوانٍ فقط.',
      descriptionEn:
          'Wireless clinical blood glucose monitoring system featuring target range color indicators and rapid 4-second lab-accurate readings.',
      dosageUsageAr:
          'توضع قطرة دم دقيقة على طرف الشريحة ذات الامتصاص السريع للحصول على القراءة الفورية.',
      dosageUsageEn:
          'Place a micro-droplet of blood on the expansive dosing edge of the strip for immediate telemetry.',
      pharmacistTipAr:
          'اغسل يديك بماء دافئ وصابون وجففها تماماً قبل القياس دون كحول (لأن بقايا الكحول تؤثر على القراءة)، ونقطة دم صغيرة كافية لنتيجة دقيقة في 4 ثوانٍ.',
      pharmacistTipEn:
          'Wash hands with warm soapy water and dry thoroughly without alcohol wipes (alcohol residue alters readings). Tiny drop yields 4s result.',
      precautionsAr:
          'استخدم فقط شرائط أكيو-تشيك إنستانت الأصلية واحرص على غلق علبة الشرائط جيداً بعد كل استخدام.',
      precautionsEn:
          'Utilize exclusively genuine Accu-Chek Instant test strips. Tightly close the container immediately after use.',
    ),
    const Medicine(
      id: 'med-36',
      nameAr: 'شرائط قياس سكر أكيو-تشيك إنستانت 50 شريط',
      nameEn: 'Accu-Chek Instant Test Strips 50 pcs',
      moleculeAr: 'شرائط اختبار إنزيمية حساسة مع حافة امتصاص واسعة',
      moleculeEn: 'Enzymatic Biosensor Strips with Expansive Dosing Area',
      dosage: '50 Test Strips',
      packInfoAr: 'علبة محكمة الإغلاق تحتوي على 50 شريط قياس',
      packInfoEn: '50 Sealed Blood Glucose Test Strips',
      manufacturer: 'Roche Diabetes Care Germany',
      categorySlug: 'devices',
      price: 290.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'يحفظ أقل من 30 درجة مئوية محكم الغلق',
      tempConditionEn: 'Store below 30°C tightly capped',
      imageUrl: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800',
      descriptionAr:
          'شرائط القياس الأصلية المعتمدة لجهاز أكيو-تشيك إنستانت، تتميز بحافة صفراء عريضة تمتص أصغر قطرة دم بسرعة فائقة وتمنحك قراءة مخبرية دقيقة.',
      descriptionEn:
          'Genuine diagnostic test strips with ultra-wide capillary dosing area requiring just 0.6 µL of capillary blood for instantaneous analysis.',
      dosageUsageAr:
          'شريط واحد لكل اختبار قياس يتم إدخاله في فتحة الجهاز المعدة لذلك.',
      dosageUsageEn:
          'Insert one strip into meter slot, dose with blood droplet, and read results.',
      pharmacistTipAr:
          'احفظ العلبة مغلقة بإحكام مباشرة بعد سحب أي شريط لمنع تأثرها بالرطوبة أو الهواء، وتأكد من تاريخ الصلاحية على العلبة.',
      pharmacistTipEn:
          'Snap the vial cap closed immediately after taking out a strip to protect active enzymes from humidity degradation.',
      precautionsAr:
          'لا تستخدم الشرائط التالفة أو المعرضة للرطوبة. لا تُحفظ في الفريزر.',
      precautionsEn:
          'Do not bend strips or expose to direct solar heat. Never store in a freezer.',
    ),
    const Medicine(
      id: 'med-37',
      nameAr: 'جهاز قياس ضغط الدم أومرون M2 ديجيتال',
      nameEn: 'Omron M2 Digital Blood Pressure Monitor',
      moleculeAr: 'مستشعر ضغط إلكتروني ذكي بتقنية Intellisense المعتمدة',
      moleculeEn: 'Intellisense Digital Oscillometric Upper-arm Sensor',
      dosage: 'Upper Arm Monitor',
      packInfoAr: 'جهاز رقمي للذراع + كفة قياس مريحة + بطاريات وحافظة',
      packInfoEn: 'Digital Monitor + Standard Cuff (22-32 cm) + Batteries & Pouch',
      manufacturer: 'Omron Healthcare Japan',
      categorySlug: 'devices',
      price: 1250.00,
      oldPrice: 1350.00,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'يحفظ في مكان جاف ومعتدل',
      tempConditionEn: 'Store in a cool dry place',
      imageUrl: 'https://images.unsplash.com/photo-1576091160399-112ba8d25d1d?w=800',
      descriptionAr:
          'جهاز قياس ضغط الدم الياباني الأكثر موثوقية في العيادات والمنازل؛ يعمل بلمسة زر واحدة، يرصد عدم انتظام ضربات القلب، ويوفر نفخاً مريحاً دقيقاً.',
      descriptionEn:
          'Clinically validated upper-arm electronic blood pressure monitor equipped with Intellisense technology and irregular heartbeat detection.',
      dosageUsageAr:
          'توضع الكفة على الذراع الأيسر أعلى الكوع بـ 2 سم في وضعية الجلوس المسترخي ثم يضغط زر التشغيل.',
      dosageUsageEn:
          'Position cuff 2cm above elbow bend on resting left arm and press start button.',
      pharmacistTipAr:
          'للحصول على أدق قراءة: استرح 5 دقائق في وضعية الجلوس، أسند ظهرك وضع الكفة على ذراعك الأيسر بمستوى قلبك، وماتتكلمش أثناء القياس أبداً.',
      pharmacistTipEn:
          'Sit relaxed with back supported for 5 minutes before measurement. Rest arm at heart level and remain completely silent during cuff inflation.',
      precautionsAr:
          'تجنب التدخين أو تناول المشروبات التي تحتوي على كافيين قبل القياس بنصف ساعة. تأكد من كفاية شحن البطاريات.',
      precautionsEn:
          'Refrain from caffeine or tobacco 30 minutes prior. Replace batteries when low indicator illuminates to ensure calibration accuracy.',
    ),
    const Medicine(
      id: 'med-38',
      nameAr: 'ترمومتر بيورير ديجيتال طبي',
      nameEn: 'Beurer FT09 Digital Clinical Thermometer',
      moleculeAr: 'حساس حراري رقمي دقيق مضاد للماء مع شاشة LCD وصافرة إنذار',
      moleculeEn: 'Waterproof Clinical Thermistor with Acoustic Signal',
      dosage: '1 Digital Device',
      packInfoAr: 'ترمومتر رقمي طبي + غطاء واقي بلاستيكي',
      packInfoEn: 'Digital Thermometer + Protective Storage Case',
      manufacturer: 'Beurer Germany',
      categorySlug: 'devices',
      price: 110.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'يحفظ في علبته الواقية بعد التطهير',
      tempConditionEn: 'Store in protective case post-disinfection',
      imageUrl: 'https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=800',
      descriptionAr:
          'مقياس حرارة طبي رقمي فائق الدقة بدون زئبق أو زجاج؛ مقاوم للماء بنسبة 100%، يطلق تنبيهاً صوتياً فور اكتمال القياس مع خاصية حفظ آخر قراءة.',
      descriptionEn:
          'Mercury-free, waterproof German clinical digital thermometer featuring acoustic completion alert and automated last-reading memory.',
      dosageUsageAr:
          'يوضع تحت اللسان أو تحت الإبط ويضغط زر التشغيل حتى سماع صافرة اكتمال القياس (30 ثانية).',
      dosageUsageEn:
          'Place sublingually or in the axilla until acoustic signal sounds (~30 seconds).',
      pharmacistTipAr:
          'ترمومتر دقيق وسهل التعقيم لكل أفراد الأسرة. عند القياس تحت الإبط، اتركه دقيقة إضافية بعد انطلاق الصافرة واضف 0.5 درجة للوصول للحرارة المركزية.',
      pharmacistTipEn:
          'Safe and mercury-free for the whole family. If measuring axillary temperature, add 0.5°C to the display reading for true core body temperature.',
      precautionsAr:
          'طهره بقطنة مبللة بكحول طبي بعد كل استخدام. لا تعرضه لماء مغلي أو حرارة تتجاوز 50 درجة مئوية.',
      precautionsEn:
          'Sanitize sensor tip with an alcohol swab after each use. Never boil or expose to temperatures exceeding 50°C.',
    ),

    // ==========================================
    // 7. باقة موسعة من الأدوية الحيوية اليومية (EXPANDED COMMUNITY ESSENTIALS)
    // ==========================================
    const Medicine(
      id: 'med-39-amaryl',
      nameAr: 'أماريل 2 مجم لتنظيم السكر',
      nameEn: 'Amaryl 2mg Tablets',
      moleculeAr: 'جليمبريد 2 مجم',
      moleculeEn: 'Glimepiride 2mg',
      dosage: '2 mg',
      packInfoAr: '30 قرص لمرضى السكري من النوع الثاني',
      packInfoEn: '30 Second-generation Sulfonylurea Tablets',
      manufacturer: 'Sanofi Aventis',
      categorySlug: 'chronic',
      price: 46.50,
      oldPrice: null,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'محفز ومنشط قوي لإفراز الإنسولين الطبيعي من خلايا بيتا بالبنكرياس، يساعد في خفض وضبط مستويات السكر في الدم بدقة لمرضى السكري من النوع الثاني.',
      descriptionEn:
          'Long-acting third-generation sulfonylurea antidiabetic stimulating pancreatic beta-cell insulin secretion.',
      dosageUsageAr:
          'قرص واحد يومياً قبل أول وجبة رئيسية (وجبة الإفطار) مباشرة مع كوب ماء.',
      dosageUsageEn:
          '1 tablet daily immediately before breakfast or first main meal with water.',
      pharmacistTipAr:
          'خده دايماً قبل الفطار بدقائق وماتفوتش الوجبة أبداً عشان مايحصلش هبوط سكر مفاجئ، وخلي دايماً معاك تمر أو حلوى سريعة للطوارئ.',
      pharmacistTipEn:
          'Take directly before breakfast and never skip meals to avert hypoglycemia. Keep rapid-acting glucose or dates accessible.',
      precautionsAr:
          'يُمنع لمرضى السكري من النوع الأول (المعتمد على الإنسولين) أو القصور الكلوي أو الكبدي الشديد.',
      precautionsEn:
          'Contraindicated in Type 1 diabetes, diabetic ketoacidosis, and severe renal or hepatic insufficiency.',
    ),
    const Medicine(
      id: 'med-40-capoten',
      nameAr: 'كابوتين 25 مجم أقراص الضغط',
      nameEn: 'Capoten 25mg Tablets',
      moleculeAr: 'كابتوبريل 25 مجم',
      moleculeEn: 'Captopril 25mg',
      dosage: '25 mg',
      packInfoAr: '20 قرص سريع الفعالية لضغط الدم',
      packInfoEn: '20 Fast-acting ACE Inhibitor Tablets',
      manufacturer: 'Bristol Myers Squibb / SmithKline',
      categorySlug: 'chronic',
      price: 18.00,
      oldPrice: null,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية محكم الغلق',
      tempConditionEn: 'Store below 25°C tightly capped',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'مثبط للإنزيم المحول للأنجيوتنسين (ACE) سريع التأثير؛ يعمل على توسيع الأوعية الدموية وخفض ضغط الدم المرتفع وحماية القلب بعد الأزمات الوعائية.',
      descriptionEn:
          'Fast-acting ACE inhibitor providing rapid systemic vasodilation for arterial hypertension, diabetic nephropathy, and post-infarction care.',
      dosageUsageAr:
          'قرص واحد إلى مرتين يومياً على معدة خاوية قبل الأكل بساعة، أو تحت اللسان في طوارئ الضغط.',
      dosageUsageEn:
          '1 tablet 1-2 times daily on an empty stomach 1 hour prior to meals, or sublingually in acute hypertensive episodes.',
      pharmacistTipAr:
          'قرص الطوارئ الشهير؛ عند ارتفاع الضغط المفاجئ، ضعه تحت اللسان ليبدأ مفعوله في خفض الضغط خلال 15 دقيقة فقط تحت إشرافنا بالصيدلية.',
      pharmacistTipEn:
          'Classic acute antihypertensive; sublingual administration achieves rapid blood pressure reduction within 15 minutes under clinical supervision.',
      precautionsAr:
          'قد يسبب كحة جافة لدى بعض المرضى. يُمنع تماماً وقطعياً أثناء فترة الحمل.',
      precautionsEn:
          'May produce dry non-productive cough. Strictly contraindicated in all trimesters of pregnancy.',
    ),
    const Medicine(
      id: 'med-41-lasix',
      nameAr: 'لاسيكس 40 مجم مدر للبول',
      nameEn: 'Lasix 40mg Diuretic Tablets',
      moleculeAr: 'فيوروسيميد 40 مجم',
      moleculeEn: 'Furosemide 40mg',
      dosage: '40 mg',
      packInfoAr: '24 قرص للتخلص من السوائل الزائدة',
      packInfoEn: '24 Potent Loop Diuretic Tablets',
      manufacturer: 'Sanofi Aventis',
      categorySlug: 'chronic',
      price: 21.00,
      oldPrice: null,
      isRxRequired: true,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1471864190281-a93a3070b6de?w=800',
      descriptionAr:
          'مدر بول عروي فائق الفعالية للتخلص السريع من احتباس السوائل وتورم القدمين والوذمة المصاحبة لقصور عضلة القلب وأمراض الكلى والكبد.',
      descriptionEn:
          'High-ceiling loop diuretic inhibiting renal sodium and chloride reabsorption, rapidly mobilizing extracellular edema fluid.',
      dosageUsageAr:
          'قرص واحد صباحاً بعد الإفطار مباشرة مع كوب ماء كامل.',
      dosageUsageEn:
          'One tablet in the morning after breakfast with a full glass of water.',
      pharmacistTipAr:
          'خده دايماً الصبح بدري وماتاخدوش بالليل أبداً عشان ماتصحاش كتير للحمام بالليل، وتناول موز أو برتقال لتعويض البوتاسيوم في جسمك.',
      pharmacistTipEn:
          'Always take early in the morning, never in the evening, to prevent nocturia disruption. Eat potassium-rich foods like bananas.',
      precautionsAr:
          'يجب فحص وظائف الكلى ومستوى البوتاسيوم بالدم دورياً. يُمنع في حالات الجفاف الشديد وانحباس البول.',
      precautionsEn:
          'Monitor serum electrolytes (potassium, sodium) periodically. Contraindicated in severe hypovolemia and anuria.',
    ),
    const Medicine(
      id: 'med-42-gaviscon',
      nameAr: 'جافيسكون أدفانس شراب لعلاج الحموضة والارتجاع',
      nameEn: 'Gaviscon Advance Suspension 150ml',
      moleculeAr: 'ألجينات الصوديوم 1000 مجم + بيكربونات البوتاسيوم 200 مجم',
      moleculeEn: 'Sodium Alginate 1000mg + Potassium Bicarbonate 200mg',
      dosage: 'Extra Strength Suspension',
      packInfoAr: 'زجاجة شراب 150 مل بنكهة النعناع المنعشة',
      packInfoEn: '150ml Mint Flavored Anti-reflux Raft Suspension',
      manufacturer: 'Reckitt Benckiser Healthcare',
      categorySlug: 'pain',
      price: 65.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية، لا يُحفظ في الفريزر',
      tempConditionEn: 'Store below 30°C, do not freeze',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'حاجز رغوي واقٍ يطفو فوق عصارة المعدة لمنع ارتداد الحمض نحو المريء والحلق، يمنحك راحة فورية تدوم حتى 4 ساعات من حرقة الصدر وفم المعدة.',
      descriptionEn:
          'Mechanically floating alginate raft suspension acting physically atop gastric contents to block acidic reflux into the esophagus for up to 4 hours.',
      dosageUsageAr:
          '5 إلى 10 مل بعد الوجبات الرئيسية وقبل النوم مباشرة.',
      dosageUsageEn:
          '5 to 10 ml after meals and at bedtime, shaken well before pouring.',
      pharmacistTipAr:
          'آمن تماماً للحوامل اللاتي يعانين من حموضة وارتجاع الحمل! ولا تشرب ماء بعده مباشرة عشان تحافظ على الطبقة العازلة فوق المعدة.',
      pharmacistTipEn:
          'Extremely safe and indicated during pregnancy reflux. Do not drink water immediately afterwards to leave the protective alginate raft intact.',
      precautionsAr:
          'افصل ساعتين على الأقل بينه وبين أي أدوية أخرى؛ حتى لا يؤثر على امتصاصها في المعدة.',
      precautionsEn:
          'Maintain a 2-hour interval before or after taking other medications to ensure unhindered gastrointestinal absorption.',
    ),
    const Medicine(
      id: 'med-43-buscopan',
      nameAr: 'بوسكوبان 10 مجم لعلاج المغص والتقلصات',
      nameEn: 'Buscopan 10mg Antispasmodic Tablets',
      moleculeAr: 'هيوسين بوتيل بروميد 10 مجم',
      moleculeEn: 'Hyoscine Butylbromide 10mg',
      dosage: '10 mg',
      packInfoAr: '20 قرص مغلف سريع لتسكين المغص المعوي والكلوي',
      packInfoEn: '20 Coated Targeted Antispasmodic Tablets',
      manufacturer: 'Sanofi / Boehringer Ingelheim',
      categorySlug: 'pain',
      price: 19.50,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'مضاد التقلصات التشنجية الأول عالمياً؛ يرخي العضلات الملساء في الجهاز الهضمي والمسالك البولية والرحم، ويسكن مغص البطن والمغص الكلوي والدورة الشهرية.',
      descriptionEn:
          'Peripheral antispasmodic acting directly on parasympathetic ganglia in abdominal smooth muscle to alleviate gastrointestinal, biliary, and renal colic.',
      dosageUsageAr:
          'قرص إلى قرصين 3 مرات يومياً عند اللزوم مع كوب ماء.',
      dosageUsageEn:
          '1 to 2 tablets 3 times daily as required with water.',
      pharmacistTipAr:
          'مسكن ومضاد تشنج نوعي يعمل مباشرة على عضلات البطن بدون ما يخدر أو يأثر على الوعي. ممتاز لمغص المعدة وتشنجات الكلى والانتفاخ.',
      pharmacistTipEn:
          'Directly relaxes visceral spasm without central sedation. Outstanding for acute intestinal griping and renal colic episodes.',
      precautionsAr:
          'يُمنع لمرضى المياه الزرقاء (الجلوكوما)، تضخم البروستاتا، وانسداد الأمعاء أو شلل القولون.',
      precautionsEn:
          'Contraindicated in narrow-angle glaucoma, mechanical gastrointestinal stenoses, and prostatic hypertrophy.',
    ),
    const Medicine(
      id: 'med-44-motilium',
      nameAr: 'موتيليوم 10 مجم لعسر الهضم والغثيان',
      nameEn: 'Motilium 10mg Prokinetic Tablets',
      moleculeAr: 'دومبيريدون 10 مجم',
      moleculeEn: 'Domperidone 10mg',
      dosage: '10 mg',
      packInfoAr: '40 قرص منظم لحركة المعدة ومضاد للقيء',
      packInfoEn: '40 Gastroprokinetic & Antiemetic Tablets',
      manufacturer: 'Janssen Pharmaceutica / Johnson & Johnson',
      categorySlug: 'pain',
      price: 42.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'منظم ومحفز لحركة المعدة ومضاد للقيء والغثيان، يعالج الشعور بالامتلاء وثقل المعدة بعد الطعام والارتجاع الناتج عن بطء تفريغ المعدة.',
      descriptionEn:
          'Dopamine D2-receptor antagonist that accelerates gastric emptying, enhances duodenal motility, and relieves postprandial fullness and nausea.',
      dosageUsageAr:
          'قرص واحد 3 مرات يومياً قبل الوجبات بـ 15 إلى 30 دقيقة.',
      dosageUsageEn:
          'One tablet 3 times daily 15 to 30 minutes before meals.',
      pharmacistTipAr:
          'خده دائماً قبل الأكل بنصف ساعة؛ فمفعوله يكمن في تهيئة المعدة وتفريغ الطعام سريعاً نحو الأمعاء لمنع الانتفاخ والارتجاع والشعور بالثقل.',
      pharmacistTipEn:
          'Take strictly 15-30 minutes before meals; pre-meal administration prepares gastric motility to smoothly propel incoming food.',
      precautionsAr:
          'لا تتجاوز 3 أقراص يومياً. لا يُستخدم لفترات تتجاوز 7 أيام متواصلة دون استشارة الصيدلي، ويُمنع لمرضى اضطراب كهربية القلب.',
      precautionsEn:
          'Do not exceed 30 mg/day or a 7-day course. Contraindicated in prolonged cardiac QT intervals and hepatic impairment.',
    ),
    const Medicine(
      id: 'med-45-telfast',
      nameAr: 'تلفاست 120 مجم مضاد للحساسية والجيوب الأنفية',
      nameEn: 'Telfast 120mg Non-drowsy Antihistamine',
      moleculeAr: 'فيكسوفينادين هيدروكلوريد 120 مجم',
      moleculeEn: 'Fexofenadine Hydrochloride 120mg',
      dosage: '120 mg Non-drowsy',
      packInfoAr: '20 قرص مغلف لا يسبب النعاس إطلاقاً',
      packInfoEn: '20 Pure Non-sedating Antihistamine Tablets',
      manufacturer: 'Sanofi Aventis',
      categorySlug: 'pain',
      price: 75.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'مضاد حساسية الجيل الثاني فائق النقاء، لا يعبر الحاجز الدماغي ولا يسبب النعاس إطلاقاً؛ يعالج حساسية الجيوب الأنفية والرشح وحكة العيون والجلد.',
      descriptionEn:
          'Selective peripheral H1-receptor antagonist providing complete 24-hour relief from seasonal allergic rhinitis and urticaria with zero sedation.',
      dosageUsageAr:
          'قرص واحد يومياً صباحاً مع كوب ماء كامل.',
      dosageUsageEn:
          'One tablet once daily in the morning with a full glass of water.',
      pharmacistTipAr:
          'الحل الأمثل للطلبة والسائقين والموظفين؛ يقضي على الرشح والعطس والهرش تماماً طوال 24 ساعة دون أي دوخة أو خمول أو رغبة في النوم!',
      pharmacistTipEn:
          'The ultimate non-drowsy choice for motorists, students, and professionals. Clears allergic rhinitis symptoms for 24 hours without daytime fatigue.',
      precautionsAr:
          'تجنب تناوله مع عصير الجريب فروت أو البرتقال؛ لأنها تقلل امتصاص الدواء في الجهاز الهضمي.',
      precautionsEn:
          'Avoid taking with grapefruit or orange fruit juices as organic anion-transporting peptides may attenuate oral bioavailability.',
    ),
    const Medicine(
      id: 'med-46-dimra',
      nameAr: 'ديمرا أقراص باسط للعضلات ومسكن للألم',
      nameEn: 'Dimra Muscle Relaxant & Analgesic Tablets',
      moleculeAr: 'ميثوكاربامول 500 مجم + ديكلوفيناك بوتاسيوم 50 مجم',
      moleculeEn: 'Methocarbamol 500mg + Diclofenac Potassium 50mg',
      dosage: 'Dual Skeletal & Analgesic Action',
      packInfoAr: '20 قرص لتشنج العضلات وآلام العمود الفقري',
      packInfoEn: '20 Dual Action Muscle Relaxant Tablets',
      manufacturer: 'Marcyrl Pharmaceuticals',
      categorySlug: 'pain',
      price: 45.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية',
      tempConditionEn: 'Store below 30°C',
      imageUrl: 'https://images.unsplash.com/photo-1587854692152-cbe660dbde88?w=800',
      descriptionAr:
          'تركيبة مزدوجة القوة تجمع بين باسط العضلات ومسكن ومضاد الالتهاب؛ تسكن تشنجات الرقبة (الوثاب)، تيبس عضلات الظهر، وآلام الانزلاق الغضروفي والمفاصل.',
      descriptionEn:
          'Synergistic combination of central skeletal muscle relaxant methocarbamol and rapid NSAID diclofenac for painful muscular spasms and lumbago.',
      dosageUsageAr:
          'قرص واحد مرتين إلى 3 مرات يومياً بعد الطعام مباشرة مع كوب ماء كبير.',
      dosageUsageEn:
          'One tablet 2 to 3 times daily immediately post-meal with a full cup of water.',
      pharmacistTipAr:
          'مثالي جداً لآلام الظهر المفاجئة والشد العضلي في الرقبة بعد النوم الخاطئ أو المجهود، ويُفضل تناوله بعد وجبة ممتلئة لحماية المعدة.',
      pharmacistTipEn:
          'Superior relief for acute wry neck (torticollis) and nocturnal muscle spasm. Always ingest after a substantive meal.',
      precautionsAr:
          'قد يسبب النعاس الخفيف، تجنب قيادة السيارة بعده. يُمنع لمرضى قرحة المعدة والقصور الكلوي الشديد.',
      precautionsEn:
          'May cause slight drowsiness; exercise caution when driving. Contraindicated in active gastric ulceration and severe renal impairment.',
    ),
    const Medicine(
      id: 'med-47-moov',
      nameAr: 'موف مساج كريم 100 جم لتسكين آلام العضلات',
      nameEn: 'Moov Rapid Pain Relief Cream 100g',
      moleculeAr: 'زيت المنثول + الكافور + زيت الكافور وزيت وينترجرين',
      moleculeEn: 'Oil of Wintergreen, Menthol, Turpentine Oil & Eucalyptus Oil',
      dosage: 'Herbal Topical Ointment',
      packInfoAr: 'أنبوبة كريم تدليك عائلي 100 جم سريعة الامتصاص',
      packInfoEn: '100g Fast Pain Relief Massage Cream',
      manufacturer: 'Paras Pharmaceuticals / Reckitt',
      categorySlug: 'pain',
      price: 48.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية محكم الغلق',
      tempConditionEn: 'Store below 25°C tightly capped',
      imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
      descriptionAr:
          'كريم التدليك العشبي السريع لتخفيف آلام الظهر وتصلب المفاصل والإجهاد العضلي؛ ينشط الدورة الدموية الموضعية ويوفر إحساساً دافئاً ومريحاً يرخي العضلات.',
      descriptionEn:
          'Ayurvedic and herbal rubefacient topical cream generating deep penetrating warmth to soothe joint stiffness, back lumbago, and muscular strain.',
      dosageUsageAr:
          'توضع كمية مناسبة ويدلك بها مكان الألم برفق مرتين إلى 3 مرات يومياً.',
      dosageUsageEn:
          'Massage a generous amount gently onto the affected area 2 to 3 times daily.',
      pharmacistTipAr:
          'دلك به مكان الشد العضلي بعد حمام دافئ، وغطي المنطقة بملابس قطنية دافئة لنوم هادئ واسترخاء تام لكافة عضلات الظهر والرقبة.',
      pharmacistTipEn:
          'Apply post-warm shower and keep the treated muscle warmly wrapped in cotton fabric for deep relaxation and nocturnal tension relief.',
      precautionsAr:
          'للاستخدام الظاهري فقط. تجنب ملامسة العينين أو الجروح المفتوحة، واغسل يديك جيداً بعد التدليك.',
      precautionsEn:
          'For external topical use only. Avoid open wounds, abrasions, and eye contact. Thoroughly wash hands after application.',
    ),
    const Medicine(
      id: 'med-48-vi-drop',
      nameAr: 'في-دروب نقط فيتامين د3 بالفم للرضع',
      nameEn: 'Vi-Drop Vitamin D3 Oral Drops 15ml',
      moleculeAr: 'فيتامين د3 النقي (كوليكالسيفيرول 2800 وحدة دولية / مل)',
      moleculeEn: 'Pure Cholecalciferol (Vitamin D3 2800 IU/ml)',
      dosage: '400 IU per 4 drops',
      packInfoAr: 'زجاجة قطارة معقمة 15 مل لصحة عظام الرضع',
      packInfoEn: '15ml Pediatric Vitamin D3 Drops Bottle',
      manufacturer: 'شركة المهن الطبية للأدوية (MUP)',
      categorySlug: 'mom-baby',
      price: 16.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'النقط الأساسية الإلزامية لجميع الأطفال الرضع من عمر يوم لدعم امتصاص الكالسيوم، الوقاية من الكساح ولين العظام، وتدعيم الجهاز المناعي للطفل.',
      descriptionEn:
          'Essential pediatric prophylactic vitamin D3 drops designed for newborns and infants to ensure optimal calcium homeostasis and bone mineralization.',
      dosageUsageAr:
          'للرضع: 4 نقاط يومياً بالفم (400 وحدة دولية) من اليوم الأول للولادة.',
      dosageUsageEn:
          'Infants: 4 drops orally once daily (equivalent to 400 IU) from birth onwards.',
      pharmacistTipAr:
          'جرعة يومية أساسية لكل طفل رضيع من أول يوم ولادة! 4 نقاط يومياً في ملعقة حليب أو مباشرة في الفم لضمان عظام قوية وأسنان سليمة ومناعة حديدية.',
      pharmacistTipEn:
          'Mandatory daily prophylaxis from day 1 of life! 4 drops daily directly or mixed with milk guarantees sturdy bones and robust pediatric immunity.',
      precautionsAr:
          'التزم بالجرعة المحددة (4 نقاط يومياً للرضيع) لمنع فرط فيتامين D، ولا تعطه جرعات مضاعفة دون استشارة الطبيب.',
      precautionsEn:
          'Adhere strictly to designated dosing (4 drops/day in infancy) to avoid hypervitaminosis D and hypercalcemia.',
    ),
    const Medicine(
      id: 'med-49-carbamide',
      nameAr: 'كارباميد كريم 10% للترطيب العميق وجلد الوزة',
      nameEn: 'Carbamide 10% Deep Hydrating Cream 30g',
      moleculeAr: 'يوريا طبية نقية 10%',
      moleculeEn: 'Pure Medical Urea 10%',
      dosage: '10% Urea',
      packInfoAr: 'أنبوبة كريم 30 جم لتنعيم وترطيب الكعبين',
      packInfoEn: '30g Intensive Keratolytic & Hydrating Cream',
      manufacturer: 'شركة النيل للأدوية والصناعات الكيماوية',
      categorySlug: 'derma',
      price: 22.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية',
      tempConditionEn: 'Store below 25°C',
      imageUrl: 'https://images.unsplash.com/photo-1556228720-195a672e8a03?w=800',
      descriptionAr:
          'الكريم الطبي الأقوى لتقشير وترطيب الجلد شديد الجفاف، علاج جلد الوزة (Keratosis Pilaris)، وتنعيم تشققات الكعبين والكوعين وخشونة الركبتين.',
      descriptionEn:
          'Potent dermatological hydro-retentive cream containing 10% urea that breaks down hyperkeratinization and deeply hydrates cracked heels.',
      dosageUsageAr:
          'يدهن موضعياً على الجلد الجاف مرتين يومياً بعد غسله وتجفيفه برفق.',
      dosageUsageEn:
          'Apply topically twice daily onto cleansed, dry skin areas.',
      pharmacistTipAr:
          'اليوريا تجذب الماء لعمق طبقات الجلد وتقشر القشور الميتة بلطف. رائع جداً للكعبين إذا دهنته قبل النوم وارتديت جورباً قطنياً لتحصل على كعبين ناعمين كالحرير!',
      pharmacistTipEn:
          'Urea draws environmental water into stratum corneum and exfoliates coarse dead keratin. Apply to heels at night with cotton socks.',
      precautionsAr:
          'مخصص للاستخدام الخارجي فقط. تجنب وضعه على الجروح المفتوحة أو الحروق أو الجلد الملتهب بشدة.',
      precautionsEn:
          'Topical external use only. Avoid application to acutely inflamed or ulcerated skin surfaces.',
    ),
    const Medicine(
      id: 'med-50-osteocare',
      nameAr: 'أوستيوكير أقراص كالسيوم وماغنسيوم ود3',
      nameEn: 'Osteocare Original Calcium Tablets',
      moleculeAr: 'كالسيوم 800 مجم + مغنيسيوم + زنك + فيتامين د3',
      moleculeEn: 'Calcium 800mg + Magnesium + Zinc + Vitamin D3',
      dosage: 'Synergistic Bone Mineral Formula',
      packInfoAr: '30 قرص بريطاني متوازن لصحة العظام والأسنان',
      packInfoEn: '30 British Bone Health Formula Tablets',
      manufacturer: 'Vitabiotics UK / Egypt',
      categorySlug: 'vitamins',
      price: 65.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية في مكان جاف',
      tempConditionEn: 'Store below 25°C in a dry place',
      imageUrl: 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
      descriptionAr:
          'التركيبة البريطانية المتوازنة رقم 1 لدعم كثافة العظام والأسنان، الوقاية من الهشاشة لدى كبار السن والسيدات، وتلبية احتياجات الكالسيوم أثناء الحمل والرضاعة.',
      descriptionEn:
          'Nutritionally balanced bone support system combining bioavailable calcium with co-factors magnesium, vitamin D3, and zinc.',
      dosageUsageAr:
          'قرصان يومياً مع الوجبة الرئيسية مع كوب ماء أو حليب.',
      dosageUsageEn:
          '2 tablets daily with your main meal, swallowed whole with water or cold beverage.',
      pharmacistTipAr:
          'يحتوي على المغنيسيوم والزنك مع الكالسيوم لضمان عدم حدوث إمساك ولتوجيه الكالسيوم مباشرة للعظام وليس لترسبات الشرايين أو الكلى.',
      pharmacistTipEn:
          'Fortified with magnesium to avert calcium-induced constipation and guide calcium deposition specifically into skeletal matrices.',
      precautionsAr:
          'لا تتناول مكملات حديد في نفس اللحظة (افصل ساعتين على الأقل بين أقراص الكالسيوم والحديد لضمان امتصاص الاثنين).',
      precautionsEn:
          'Do not ingest simultaneously with iron supplements. Space them at least 2 hours apart to avoid absorption competition.',
    ),
    const Medicine(
      id: 'med-51-zinctron',
      nameAr: 'زنكترون كبسول للمناعة ونضارة الشعر',
      nameEn: 'Zinctron Amino Acid Chelate Capsules',
      moleculeAr: 'زنك مخلبي 11 مجم + نحاس + فيتامين C + فيتامين B6',
      moleculeEn: 'Chelated Zinc 11mg + Copper + Vitamin C + B6',
      dosage: 'Amino Acid Chelate',
      packInfoAr: '30 كبسولة لتقوية المناعة وبصيلات الشعر',
      packInfoEn: '30 High Bioavailability Chelate Capsules',
      manufacturer: 'Nerhadou International',
      categorySlug: 'vitamins',
      price: 50.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: false,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 30 درجة مئوية في مكان جاف',
      tempConditionEn: 'Store below 30°C in a dry place',
      imageUrl: 'https://images.unsplash.com/photo-1585435557343-3b092031a831?w=800',
      descriptionAr:
          'مكمل زنك متطور محمل على أحماض أمينية لامتصاص ثلاثي القوة، يدعم كفاءة الجهاز المناعي، يحفز نمو الشعر ويقلل تساقطه، ويسرع التئام الجروح وتجديد خلايا البشرة.',
      descriptionEn:
          'Advanced zinc amino acid chelate bonded for superior mucosal assimilation without gastric irritation, combined with synergistic copper and vitamin C.',
      dosageUsageAr:
          'كبسولة واحدة يومياً بعد وجبة الغداء مع كوب ماء كبير.',
      dosageUsageEn:
          'One capsule daily after lunch with a full glass of water.',
      pharmacistTipAr:
          'الزنك المخلبي لطيف جداً على المعدة ولا يسبب غثياناً مثل مركبات الزنك العادية، وممتاز جداً لتقوية بصيلات الشعر وتخفيف التساقط الموسمي.',
      pharmacistTipEn:
          'Amino acid chelation provides maximum intestinal tolerance without common zinc metallic nausea. Promotes robust hair density and wound healing.',
      precautionsAr:
          'يُفضل تناوله بعد وجبة ممتلئة لتجنب أي إزعاج للمعدة لدى أصحاب الجهاز الهضمي الحساس.',
      precautionsEn:
          'Best taken after a hearty meal to prevent stomach sensitivity in predisposed individuals.',
    ),
    const Medicine(
      id: 'med-52-depovit',
      nameAr: 'ديبوفيت ب12 أمبول طويل المفعول للأعصاب',
      nameEn: 'Depovit B12 1000mcg Depot Ampoules',
      moleculeAr: 'هيدروكسوكوبالامين 1000 ميكروجرام',
      moleculeEn: 'Hydroxocobalamin 1000mcg',
      dosage: '1000 mcg Depot Injection',
      packInfoAr: 'علبة 3 أمبولات للحقن العضلي طويل المفعول',
      packInfoEn: 'Box of 3 Long-acting Depot IM Ampoules',
      manufacturer: 'شركة العامرية للأدوية (Amriya)',
      categorySlug: 'vitamins',
      price: 42.00,
      oldPrice: null,
      isRxRequired: false,
      isChronic: true,
      inStock: true,
      tempConditionAr: 'حفظ أقل من 25 درجة مئوية بعيداً عن الضوء المباشر',
      tempConditionEn: 'Store below 25°C protected from light',
      imageUrl: 'https://images.unsplash.com/photo-1550572017-edd951aa8f72?w=800',
      descriptionAr:
          'حقن فيتامين ب12 طويلة المفعول والأسرع تأثيراً في علاج الأنيميا الخبيثة، تنميل وضعف الأعصاب الطرفية، والإجهاد البدني والذهني المزمن؛ تدوم فعاليتها لأسابيع.',
      descriptionEn:
          'Long-acting depot Vitamin B12 formulation with sustained plasma protein binding, indicated for pernicious anemia and peripheral polyneuropathies.',
      dosageUsageAr:
          'أمبولة واحدة حقناً عضلياً أسبوعياً أو كل أسبوعين حسب الإشراف الصيدلاني.',
      dosageUsageEn:
          'One ampoule by deep intramuscular injection weekly or biweekly as clinically indicated.',
      pharmacistTipAr:
          'الهيدروكسوكوبالامين يظل في الكبد والدم أطول بكثير من فيتامين ب12 العادي، مما يمنحك طاقة متجددة ويقضي على رجفة وتنميل اليدين والقدمين بشكل ملحوظ.',
      pharmacistTipEn:
          'Hydroxocobalamin demonstrates superior tissue retention compared to cyanocobalamin, providing enduring replenishment for peripheral nerve myelin sheaths.',
      precautionsAr:
          'للإعطاء بالحقن العضلي فقط بواسطة ممارس رعاية صحية مرخص.',
      precautionsEn:
          'For deep intramuscular administration only under authorized healthcare oversight.',
    ),
  ];
}

