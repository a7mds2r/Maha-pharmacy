import 'package:flutter/foundation.dart';

import '../models/order.dart';
import '../services/order_service.dart';

class OrderState extends ChangeNotifier {
  PharmacyOrder? _activeOrder;
  final List<PharmacyOrder> _orderHistory = [];

  PharmacyOrder? get activeOrder => _activeOrder;
  List<PharmacyOrder> get orderHistory => List.unmodifiable(_orderHistory);
  List<PharmacyOrder> get allOrders => [
        if (_activeOrder != null) _activeOrder!,
        ..._orderHistory,
      ];

  void setActiveOrder(PharmacyOrder order) {
    _activeOrder = order;
    notifyListeners();
  }

  void resolvePharmacistAction({required bool approved}) {
    if (_activeOrder == null) return;

    final confirmedIndex = (_activeOrder!.stages.length > 2) ? 2 : 1;
    updateOrderStage(confirmedIndex,
        note: approved
            ? 'وافق العميل على استشارة الصيدلي'
            : 'اكتفى العميل بالأصناف الأساسية');
  }

  void updateOrderStage(int newStageIndex, {String? note}) {
    if (_activeOrder == null) return;

    final targetIndex = newStageIndex.clamp(0, _activeOrder!.stages.length - 1);
    final updatedStages =
        List<OrderStage>.generate(_activeOrder!.stages.length, (i) {
      final s = _activeOrder!.stages[i];
      if (i < targetIndex) {
        return s.copyWith(isCompleted: true, isCurrent: false);
      } else if (i == targetIndex) {
        return s.copyWith(
          isCompleted: false,
          isCurrent: true,
          timeAr: 'جارٍ الآن',
          timeEn: 'In Progress',
          noteAr: note ?? s.noteAr,
          noteEn: note ?? s.noteEn,
        );
      } else {
        return s.copyWith(isCompleted: false, isCurrent: false);
      }
    });

    _activeOrder = _activeOrder!.copyWith(
      currentStageIndex: targetIndex,
      stages: updatedStages,
      requiresAction: false,
    );

    notifyListeners();
  }

  void updatePharmacistNotes(String notes) {
    if (_activeOrder == null) return;
    _activeOrder = _activeOrder!.copyWith(internalPharmacistNotes: notes);
    notifyListeners();
  }

  void recordPharmacistApproval(
      {required bool approved, double? verifiedPrice}) {
    if (_activeOrder == null) return;
    _activeOrder = _activeOrder!.copyWith(
      isPharmacistApproved: approved,
      total: verifiedPrice ?? _activeOrder!.total,
    );
    notifyListeners();
  }

  Future<void> markOrderAsDelivered() async {
    if (_activeOrder == null) return;

    final lastIndex = _activeOrder!.stages.length - 1;
    updateOrderStage(lastIndex, note: 'تم استلام الأدوية بنجاح');

    // Automatically notify Owner & Dr. Maha on Telegram
    final order = _activeOrder!;
    final itemNames = order.items.map((i) => i.medicine.nameAr).toList();
    await OrderService.notifyOrderDelivered(
      orderId: order.id,
      orderNumber: order.orderNumber,
      customerName: order.patientName,
      customerPhone: order.patientPhone,
      deliveryAddress: order.deliveryAddress,
      deliveredItemNames: itemNames,
    );
  }

  void placeNewOrder(PharmacyOrder order) {
    if (_activeOrder != null) {
      _orderHistory.insert(0, _activeOrder!);
    }
    _activeOrder = order;
    notifyListeners();
  }
}
