class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static const String createOrderFunctionUrl = '$url/functions/v1/create-order';
  static const String uploadPrescriptionFunctionUrl = '$url/functions/v1/upload-prescription';
  static const String notifyAdminsFunctionUrl = '$url/functions/v1/notify-admins';
  static const String orderEventFunctionUrl = '$url/functions/v1/order-event';
}
