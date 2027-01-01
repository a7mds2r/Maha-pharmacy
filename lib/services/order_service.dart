import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../core/constants/supabase_config.dart';
import '../models/cart_item.dart';

class OrderSubmissionResult {
  final bool success;
  final String? orderId;
  final String? orderNumber;
  final String? errorMessage;

  const OrderSubmissionResult({
    required this.success,
    this.orderId,
    this.orderNumber,
    this.errorMessage,
  });
}

class PrescriptionUploadResult {
  final bool success;
  final String? prescriptionId;
  final String? storagePath;
  final String? errorMessage;

  const PrescriptionUploadResult({
    required this.success,
    this.prescriptionId,
    this.storagePath,
    this.errorMessage,
  });
}

class OrderService {
  OrderService._();

  /// Create a new order via Supabase Edge Function
  static Future<OrderSubmissionResult> submitOrder({
    required String customerName,
    required String customerPhone,
    required String orderType, // 'delivery' or 'pickup'
    required String? deliveryAddress,
    required String? customerNotes,
    required List<CartItem> items,
    String? idempotencyKey,
    bool hasPrescription = false,
  }) async {
    try {
      final payload = {
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'order_type': orderType,
        'delivery_address': deliveryAddress,
        'customer_notes': customerNotes,
        'idempotency_key': idempotencyKey,
        'has_prescription': hasPrescription,
        'items': items
            .map((item) => {
                  'medicine_name': item.medicine.nameAr,
                  'quantity': item.quantity,
                  'notes': '${item.medicine.manufacturer} (${item.medicine.dosage})',
                })
            .toList(),
      };

      final response = await http.post(
        Uri.parse(SupabaseConfig.createOrderFunctionUrl),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'apikey': SupabaseConfig.anonKey,
          'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
        },
        body: jsonEncode(payload),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode >= 200 && response.statusCode < 300 && data['success'] == true) {
        final orderData = data['order'];
        return OrderSubmissionResult(
          success: true,
          orderId: orderData['id'],
          orderNumber: orderData['order_number'],
        );
      } else {
        return OrderSubmissionResult(
          success: false,
          errorMessage: data['error'] ?? 'فشل في حفظ الطلب في السيرفر',
        );
      }
    } catch (e) {
      debugPrint('OrderService.submitOrder error: $e');
      return OrderSubmissionResult(
        success: false,
        errorMessage: 'حدث خطأ في الاتصال بالإنترنت: $e',
      );
    }
  }

  /// Upload multiple prescription and medicine box images for a single order
  static Future<List<PrescriptionUploadResult>> uploadPrescriptionImages({
    required String orderId,
    required String orderNumber,
    required String phone,
    required List<File> imageFiles,
  }) async {
    final results = <PrescriptionUploadResult>[];
    for (final file in imageFiles) {
      final res = await uploadPrescriptionImage(orderId: orderId, imageFile: file);
      results.add(res);
    }
    // Ask the server to alert the pharmacy once the images are stored.
    // The server checks order number + phone before sending anything.
    await requestOrderAlert(orderNumber: orderNumber, phone: phone);
    return results;
  }

  /// Upload real prescription image file to private storage
  static Future<PrescriptionUploadResult> uploadPrescriptionImage({
    required String orderId,
    required File imageFile,
  }) {
    final filename = imageFile.path.split(Platform.pathSeparator).last;
    final ext = filename.contains('.') ? filename.split('.').last.toLowerCase() : 'jpg';
    String subType = 'jpeg';
    if (ext == 'png') {
      subType = 'png';
    } else if (ext == 'webp') {
      subType = 'webp';
    } else if (ext == 'gif') {
      subType = 'gif';
    } else if (ext == 'bmp') {
      subType = 'bmp';
    } else if (ext == 'heic' || ext == 'heif') {
      subType = 'heic';
    }
    return uploadPrescriptionFile(
      orderId: orderId,
      file: imageFile,
      mimeType: 'image/$subType',
      fallbackName: filename.isEmpty ? 'prescription.jpg' : filename,
    );
  }

  /// Upload any accepted prescription file. A PDF goes up as a document with
  /// its own type; the server sniffs the bytes either way and does not trust
  /// this header.
  static Future<PrescriptionUploadResult> uploadPrescriptionFile({
    required String orderId,
    required File file,
    required String mimeType,
    String? fallbackName,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(SupabaseConfig.uploadPrescriptionFunctionUrl),
      );

      request.headers['apikey'] = SupabaseConfig.anonKey;
      request.headers['Authorization'] = 'Bearer ${SupabaseConfig.anonKey}';
      request.fields['order_id'] = orderId;

      final fileBytes = await file.readAsBytes();
      final pickedName = file.path.split(Platform.pathSeparator).last;
      final filename = pickedName.isEmpty
          ? (fallbackName ?? 'prescription')
          : pickedName;

      final parts = mimeType.split('/');
      final type = parts.isNotEmpty ? parts.first : 'application';
      final subType = parts.length > 1 ? parts[1] : 'octet-stream';

      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        fileBytes,
        filename: filename,
        contentType: MediaType(type, subType),
      );

      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final data = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode >= 200 && response.statusCode < 300 && data['success'] == true) {
        final rx = data['prescription'];
        return PrescriptionUploadResult(
          success: true,
          prescriptionId: rx['id'],
          storagePath: rx['storage_path'],
        );
      } else {
        return PrescriptionUploadResult(
          success: false,
          errorMessage: data['error'] ?? 'فشل في رفع صورة الروشتة',
        );
      }
    } catch (e) {
      debugPrint('OrderService.uploadPrescriptionFile error: $e');
      return PrescriptionUploadResult(
        success: false,
        errorMessage: 'خطأ أثناء رفع الملف: $e',
      );
    }
  }

  /// Get real device GPS location with permissions check and fallbacks
  static Future<Position?> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return null;
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  /// Ask the backend to alert the pharmacy about an existing order.
  /// The server verifies order number + phone, so the app never chooses
  /// what the staff chat receives.
  static Future<bool> requestOrderAlert({
    required String orderNumber,
    required String phone,
  }) {
    return _sendOrderEvent(
      orderNumber: orderNumber,
      phone: phone,
      eventType: 'new_order',
    );
  }

  /// Notify owner & admins on Telegram that the customer received the order
  static Future<bool> notifyOrderDelivered({
    required String orderNumber,
    required String phone,
  }) {
    return _sendOrderEvent(
      orderNumber: orderNumber,
      phone: phone,
      eventType: 'delivered',
    );
  }

  static Future<bool> _sendOrderEvent({
    required String orderNumber,
    required String phone,
    required String eventType,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(SupabaseConfig.orderEventFunctionUrl),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'apikey': SupabaseConfig.anonKey,
          'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
        },
        body: jsonEncode({
          'order_number': orderNumber,
          'phone': phone,
          'event_type': eventType,
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }
      debugPrint('Order event rejected with status ${response.statusCode}');
      return false;
    } catch (e) {
      debugPrint('Order event failed: $e');
      return false;
    }
  }
}
