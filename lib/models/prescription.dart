class Prescription {
  final String id;
  final String? imagePath;
  final String? imageUrl;
  final String patientName;
  final String? insuranceNumber;
  final String? notes;
  final bool allowSubstitutes;
  final String fulfillmentType; // 'home' or 'pickup'
  final String deliveryAddress;
  final DateTime createdAt;
  final String status; // 'pending_review', 'verified', 'preparing', 'completed'

  const Prescription({
    required this.id,
    this.imagePath,
    this.imageUrl,
    required this.patientName,
    this.insuranceNumber,
    this.notes,
    this.allowSubstitutes = true,
    this.fulfillmentType = 'home',
    required this.deliveryAddress,
    required this.createdAt,
    this.status = 'pending_review',
  });
}
