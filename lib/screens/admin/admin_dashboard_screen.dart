import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/medicine.dart';
import '../../models/order.dart';
import '../../state/app_state.dart';
import '../../state/order_state.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedNavIndex =
      0; // 0: Overview, 1: Orders Queue, 2: Inventory, 3: Customers
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _alternativeController = TextEditingController();

  @override
  void dispose() {
    _priceController.dispose();
    _notesController.dispose();
    _alternativeController.dispose();
    super.dispose();
  }

  void _showPrescriptionZoom(BuildContext context, String? imageUrl) {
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
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl ?? AppConstants.samplePrescriptionUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text(
                          'Prescription Image Available on Medical Server'),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(ctx),
              icon: const CircleAvatar(
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final orderState = context.watch<OrderState>();
    final isArabic = appState.isArabic;
    final isWide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerHigh,
      appBar: AppBar(
        backgroundColor: AppColors.onSurface,
        foregroundColor: AppColors.onAccent,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.local_pharmacy,
                  color: AppColors.onSurface, size: 18),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'لوحة تحكم صيدلية د. مها'
                      : 'Maha Pharmacy Admin Portal',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  isArabic
                      ? 'النظام الصيدلي السريري الموحد • 2026'
                      : 'Clinical Pharmacy Management System • 2026',
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.onSurfaceFixed),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => appState.toggleLanguage(),
            icon: const Icon(Icons.translate,
                color: AppColors.tertiaryFixed, size: 16),
            label: Text(
              isArabic ? 'EN' : 'عربي',
              style: const TextStyle(
                  color: AppColors.accent, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.exit_to_app_rounded, color: Colors.white),
            tooltip: isArabic ? 'العودة لتطبيق المرضى' : 'Exit Admin',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                // Desktop Sidebar
                _buildSidebar(isArabic),
                Expanded(
                    child: _buildBodyContent(context, orderState, isArabic)),
              ],
            )
          : Column(
              children: [
                // Mobile Tab Bar
                _buildMobileTabBar(isArabic),
                Expanded(
                    child: _buildBodyContent(context, orderState, isArabic)),
              ],
            ),
    );
  }

  Widget _buildSidebar(bool isArabic) {
    return Container(
      width: 250,
      color: AppColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.secondaryContainer,
                  child: Icon(Icons.person, color: AppColors.onSurface),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'د. مها أحمد' : 'Dr. Maha Ahmed',
                      style: const TextStyle(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                    Text(
                      isArabic ? 'صيدلي مسؤول' : 'Chief Pharmacist',
                      style: const TextStyle(
                          color: AppColors.onSurfaceVariant, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(color: Color(0x33FFFFFF), height: 1),
          const SizedBox(height: 10),
          _sidebarItem(0, Icons.dashboard_rounded,
              isArabic ? 'نظرة عامة وإحصائيات' : 'Dashboard Stats'),
          _sidebarItem(1, Icons.assignment_rounded,
              isArabic ? 'قائمة الطلبات والمراجعة' : 'Orders Queue'),
          _sidebarItem(2, Icons.inventory_2_rounded,
              isArabic ? 'مخزون الأدوية والأسعار' : 'Inventory & Stock'),
          _sidebarItem(3, Icons.people_alt_rounded,
              isArabic ? 'سجلات المرضى' : 'Customer Records'),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.shield_rounded,
                      color: AppColors.tertiaryFixed, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isArabic
                          ? 'نظام مشفر ومطابق لوزارة الصحة'
                          : 'HIPAA/MoH Compliant System',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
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

  Widget _sidebarItem(int index, IconData icon, String title) {
    final isSelected = _selectedNavIndex == index;
    return ListTile(
      selected: isSelected,
      selectedTileColor: AppColors.secondaryContainer.withValues(alpha: 0.2),
      leading: Icon(icon,
          color: isSelected ? AppColors.accent : AppColors.onSurfaceVariant),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppColors.onSurface : AppColors.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          fontSize: 13,
        ),
      ),
      onTap: () => setState(() => _selectedNavIndex = index),
    );
  }

  Widget _buildMobileTabBar(bool isArabic) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _mobileTabItem(
              0, Icons.dashboard_rounded, isArabic ? 'الإحصائيات' : 'Stats'),
          _mobileTabItem(
              1, Icons.assignment_rounded, isArabic ? 'الطلبات' : 'Orders'),
          _mobileTabItem(
              2, Icons.inventory_2_rounded, isArabic ? 'المخزون' : 'Stock'),
          _mobileTabItem(
              3, Icons.people_alt_rounded, isArabic ? 'المرضى' : 'Patients'),
        ],
      ),
    );
  }

  Widget _mobileTabItem(int index, IconData icon, String label) {
    final isSelected = _selectedNavIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedNavIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.onSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: isSelected ? AppColors.onAccent : AppColors.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? AppColors.onAccent : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent(
      BuildContext context, OrderState orderState, bool isArabic) {
    switch (_selectedNavIndex) {
      case 0:
        return _buildOverview(context, orderState, isArabic);
      case 1:
        return _buildOrdersQueue(context, orderState, isArabic);
      case 2:
        return _buildInventoryManager(context, isArabic);
      case 3:
        return _buildCustomerRecords(context, isArabic);
      default:
        return _buildOverview(context, orderState, isArabic);
    }
  }

  // Tab 0: Dashboard Statistics Overview
  Widget _buildOverview(
      BuildContext context, OrderState orderState, bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'مؤشرات الأداء السريري والطلبات'
                : 'Clinical KPI & Orders Overview',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 16),
          // KPI Metric Cards: two per row, full width on a phone.
          Row(
            children: [
              Expanded(
                child: _kpiCard(
                    isArabic ? 'طلبات جديدة قيد المراجعة' : 'Pending Reviews',
                    '٣',
                    Icons.pending_actions_rounded,
                    AppColors.accent.withValues(alpha: 0.16),
                    AppColors.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kpiCard(
                    isArabic ? 'تم تأكيدها وتجهيزها' : 'Confirmed Orders',
                    '١٤',
                    Icons.check_circle_outline,
                    AppColors.secondaryContainer,
                    AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _kpiCard(
                    isArabic ? 'في طريق التوصيل المبرد' : 'Out for Delivery',
                    '٥',
                    Icons.delivery_dining_rounded,
                    AppColors.surfaceContainerHigh,
                    AppColors.onSurfaceVariant),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _kpiCard(
                    isArabic ? 'إجمالي طلبات اليوم' : 'Completed Today',
                    '٢٨',
                    Icons.task_alt_rounded,
                    AppColors.surfaceContainerHigh,
                    AppColors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 0),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [],
          ),
          const SizedBox(height: 24),

          // Active Critical Review Focus
          Text(
            isArabic
                ? 'الطلب النشط المطلوب مراجعته حالياً'
                : 'Active Order Pending Review',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 12),
          if (orderState.activeOrder != null)
            _buildOrderReviewCard(
                context, orderState.activeOrder!, orderState, isArabic)
          else
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  border: Border.all(color: AppColors.hairline),
                  borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: Text(isArabic
                    ? 'لا توجد طلبات معلقة للمراجعة حالياً'
                    : 'No pending orders for review'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kpiCard(
      String title, String count, IconData icon, Color bg, Color textCol) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
        boxShadow: const [
          BoxShadow(
              color: Color(0x00000000), blurRadius: 10, offset: Offset(0, 3))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: textCol, size: 20),
              ),
              Text(count,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface)),
            ],
          ),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }

  // Tab 1: Orders Queue & Full Review Console
  Widget _buildOrdersQueue(
      BuildContext context, OrderState orderState, bool isArabic) {
    final allOrders = orderState.allOrders;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'قائمة مراجعة الروشتات والطلبات'
                : 'Prescription Review & Orders Queue',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 14),
          ...allOrders.map((order) =>
              _buildOrderReviewCard(context, order, orderState, isArabic)),
        ],
      ),
    );
  }

  Widget _buildOrderReviewCard(BuildContext context, PharmacyOrder order,
      OrderState orderState, bool isArabic) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.hairline),
        boxShadow: const [
          BoxShadow(
              color: Color(0x00000000), blurRadius: 12, offset: Offset(0, 3))
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Order Number & Stage Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('#${order.orderNumber}',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onSurface)),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryContainer,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      order.stages[order.currentStageIndex]
                          .localizedTitle(isArabic),
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurface),
                    ),
                  ),
                ],
              ),
              Text(
                '${order.total.toStringAsFixed(2)} ${isArabic ? "ج.م" : "EGP"}',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface),
              ),
            ],
          ),
          const Divider(height: 20),

          // Customer details & Phone
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        '${isArabic ? "المريض:" : "Patient:"} ${order.patientName}',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                        '${isArabic ? "الهاتف:" : "Phone:"} ${order.patientPhone}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.outline)),
                    const SizedBox(height: 2),
                    Text(
                        '${isArabic ? "العنوان:" : "Address:"} ${order.deliveryAddress}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.outline)),
                  ],
                ),
              ),
              // Prescription Thumbnail with Zoom Button
              if (order.prescriptionImageUrl != null)
                GestureDetector(
                  onTap: () => _showPrescriptionZoom(
                      context, order.prescriptionImageUrl),
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.onSurface, width: 1.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            order.prescriptionImageUrl!,
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.receipt_long,
                                color: AppColors.onSurface),
                          ),
                        ),
                        const Positioned(
                          right: 2,
                          bottom: 2,
                          child: CircleAvatar(
                            radius: 10,
                            backgroundColor: AppColors.onSurface,
                            child: Icon(Icons.zoom_in,
                                color: AppColors.onAccent, size: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Requested Products Checklist
          Text(
              isArabic
                  ? 'الأصناف المطلوبة والتحقق السريري:'
                  : 'Requested Items & Clinical Check:',
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface)),
          const SizedBox(height: 6),
          ...order.items.map((item) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                        '${item.medicine.nameAr} (${item.medicine.dosage}) x${item.quantity}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Row(
                      children: [
                        Text(
                            '${(item.medicine.price * item.quantity).toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.onSurface, size: 16),
                      ],
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 14),

          // Pharmacist Action Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Advance to Next Stage Button
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.onSurface,
                  foregroundColor: AppColors.onAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  final nextStage = (order.currentStageIndex + 1).clamp(0, 7);
                  if (nextStage == 7) {
                    orderState.markOrderAsDelivered();
                  } else {
                    orderState.updateOrderStage(nextStage);
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.onSurface,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      content: Text(
                        isArabic
                            ? (nextStage == 7
                                ? 'تم استلام الطلب وإرسال الإشعار للإدارة'
                                : 'تم تحديث مرحلة الطلب إلى: ${order.stages[nextStage].titleAr}')
                            : (nextStage == 7
                                ? 'Order delivered and owner notified on Telegram'
                                : 'Advanced to: ${order.stages[nextStage].titleEn}'),
                        style: const TextStyle(
                          color: AppColors.onAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded, color: AppColors.onAccent, size: 16),
                label: Text(
                  isArabic ? 'نقل للمرحلة التالية' : 'Next Stage',
                  style: const TextStyle(color: AppColors.onAccent, fontWeight: FontWeight.bold),
                ),
              ),
              // Call Customer
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.onSurface),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(isArabic
                            ? 'جارٍ الاتصال بالمريض: ${order.patientPhone}'
                            : 'Calling patient: ${order.patientPhone}')),
                  );
                },
                icon: const Icon(Icons.phone_rounded, size: 16),
                label: Text(isArabic ? 'اتصال بالمريض' : 'Call Patient'),
              ),
              // Record Approval
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  side: const BorderSide(color: AppColors.accent),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  orderState.recordPharmacistApproval(approved: true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(isArabic
                            ? 'تم تسجيل موافقة المريض الهاتفية والسريرية بنجاح'
                            : 'Customer approval verified')),
                  );
                },
                icon: const Icon(Icons.verified_rounded, size: 16),
                label: Text(isArabic ? 'تسجيل الموافقة' : 'Verify Approval'),
              ),
              // Add Internal Notes
              TextButton.icon(
                onPressed: () =>
                    _showAddNoteDialog(context, orderState, isArabic),
                icon: const Icon(Icons.edit_note_rounded, size: 18),
                label: Text(isArabic ? 'ملاحظة صيدلية' : 'Add Note'),
              ),
            ],
          ),
          if (order.internalPharmacistNotes != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.tertiaryFixed.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.note_alt_outlined,
                      size: 14, color: AppColors.onTertiaryFixed),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${isArabic ? "ملاحظة د. مها:" : "Dr. Maha Note:"} ${order.internalPharmacistNotes}',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onTertiaryFixed),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddNoteDialog(
      BuildContext context, OrderState orderState, bool isArabic) {
    _notesController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(isArabic
            ? 'إضافة ملاحظة سريرية داخلية'
            : 'Add Internal Clinical Note'),
        content: TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: isArabic
                ? 'اكتب ملاحظات الجرعات أو تعليمات التوصيل الصيدلاني...'
                : 'Enter dosage notes or delivery precautions...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(isArabic ? 'إلغاء' : 'Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.onSurface,
                foregroundColor: AppColors.onAccent),
            onPressed: () {
              if (_notesController.text.trim().isNotEmpty) {
                orderState.updatePharmacistNotes(_notesController.text.trim());
              }
              Navigator.pop(ctx);
            },
            child: Text(
              isArabic ? 'حفظ' : 'Save',
              style: const TextStyle(color: AppColors.onAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // Tab 2: Medicine Inventory & Pricing
  Widget _buildInventoryManager(BuildContext context, bool isArabic) {
    final catalog = Medicine.sampleCatalog;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'مخزون الأدوية والأسعار الجبرية (صيدلية د. مها)'
                : 'Medicine Inventory & Official Pricing',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 14),
          ...catalog.map((med) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.onAccent,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.hairline),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        med.imageUrl,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                            Icons.medication,
                            size: 40,
                            color: AppColors.onSurface),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(med.localizedName(isArabic),
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold)),
                          Text(
                              '${med.dosage} • ${med.localizedMolecule(isArabic)}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.outline)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: med.inStock
                                      ? AppColors.secondaryContainer
                                      : AppColors.errorContainer,
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  med.inStock
                                      ? (isArabic
                                          ? 'متوفر بالمخزن'
                                          : 'In Stock')
                                      : (isArabic ? 'نفد' : 'Out of Stock'),
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    color: med.inStock
                                        ? AppColors.primary
                                        : AppColors.error,
                                  ),
                                ),
                              ),
                              if (med.isRxRequired) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiaryFixed,
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: const Text('Rx Only',
                                      style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${med.price.toStringAsFixed(2)} ج.م',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface)),
                        const SizedBox(height: 4),
                        TextButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(isArabic
                                      ? 'تعديل سعر ${med.nameAr}'
                                      : 'Edit price for ${med.nameEn}')),
                            );
                          },
                          child: Text(isArabic ? 'تعديل السعر' : 'Update Price',
                              style: const TextStyle(fontSize: 11)),
                        ),
                      ],
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // Tab 3: Customer Records
  Widget _buildCustomerRecords(BuildContext context, bool isArabic) {
    final patients = [
      {
        'name': 'أحمد متولي',
        'phone': '01099238914',
        'orders': '5',
        'tag': 'Chronic Rx'
      },
      {
        'name': 'أحمد محمود',
        'phone': '01123456789',
        'orders': '12',
        'tag': 'VIP Patient'
      },
      {
        'name': 'محمد إبراهيم',
        'phone': '01298765432',
        'orders': '2',
        'tag': 'New Customer'
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic
                ? 'سجلات المرضى واستشارات صيدلية د. مها'
                : 'Patient Records & Consultations',
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface),
          ),
          const SizedBox(height: 14),
          ...patients.map((p) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.hairline),
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppColors.secondaryContainer,
                      child: Icon(Icons.person, color: AppColors.onSurface),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p['name']!,
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold)),
                          Text(p['phone']!,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.outline)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                          '${p['orders']} ${isArabic ? "طلبات" : "orders"}',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

