enum SwapStatus {
  pending('Pending'),
  accepted('Accepted'),
  declined('Declined');

  const SwapStatus(this.label);
  final String label;
}

class SwapOffer {
  final String id;
  final String offeredItemId;
  final String offeredTitle;
  final String offeredImage;
  final String requestedItemId;
  final String requestedTitle;
  final String requestedImage;
  final String sellerName;
  final String message;
  final DateTime date;
  final SwapStatus status;

  const SwapOffer({
    required this.id,
    required this.offeredItemId,
    required this.offeredTitle,
    required this.offeredImage,
    required this.requestedItemId,
    required this.requestedTitle,
    required this.requestedImage,
    required this.sellerName,
    required this.date,
    this.message = '',
    this.status = SwapStatus.pending,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'offeredItemId': offeredItemId,
        'offeredTitle': offeredTitle,
        'offeredImage': offeredImage,
        'requestedItemId': requestedItemId,
        'requestedTitle': requestedTitle,
        'requestedImage': requestedImage,
        'sellerName': sellerName,
        'message': message,
        'date': date.toIso8601String(),
        'status': status.name,
      };

  factory SwapOffer.fromJson(Map<String, dynamic> json) {
    return SwapOffer(
      id: json['id'],
      offeredItemId: json['offeredItemId'],
      offeredTitle: json['offeredTitle'],
      offeredImage: json['offeredImage'] ?? '',
      requestedItemId: json['requestedItemId'],
      requestedTitle: json['requestedTitle'],
      requestedImage: json['requestedImage'] ?? '',
      sellerName: json['sellerName'],
      message: json['message'] ?? '',
      date: DateTime.parse(json['date']),
      status: SwapStatus.values.byName(json['status']),
    );
  }
}
