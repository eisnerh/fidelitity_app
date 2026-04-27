// Modelos para fidelización 100 % local (sin servidor).

class LocalLoyaltyException implements Exception {
  LocalLoyaltyException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Franchisee {
  Franchisee({required this.id, required this.name, this.code = ''});
  final int id;
  final String name;
  final String code;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
      };

  factory Franchisee.fromJson(Map<String, dynamic> j) {
    return Franchisee(
      id: (j['id'] as num).toInt(),
      name: (j['name'] as String?) ?? '',
      code: (j['code'] as String?) ?? '',
    );
  }
}

class StoredCoupon {
  StoredCoupon({
    required this.id,
    required this.franchiseeId,
    this.locationNote,
    required this.invoiceNumber,
    required this.kind,
    this.discountPercent,
    this.discountAmount,
    this.rewardDescription,
    required this.publicToken,
    required this.status,
    required this.createdAtIso,
    this.redeemedAtIso,
  });

  final int id;
  final int franchiseeId;
  final String? locationNote;
  final String invoiceNumber;
  final String kind;
  final double? discountPercent;
  final double? discountAmount;
  final String? rewardDescription;
  final String publicToken;
  final String status;
  final String createdAtIso;
  final String? redeemedAtIso;

  Map<String, dynamic> toJson() => {
        'id': id,
        'franchisee_id': franchiseeId,
        if (locationNote != null) 'location_note': locationNote,
        'invoice_number': invoiceNumber,
        'kind': kind,
        if (discountPercent != null) 'discount_percent': discountPercent,
        if (discountAmount != null) 'discount_amount': discountAmount,
        if (rewardDescription != null) 'reward_description': rewardDescription,
        'public_token': publicToken,
        'status': status,
        'created_at': createdAtIso,
        if (redeemedAtIso != null) 'redeemed_at': redeemedAtIso,
      };

  factory StoredCoupon.fromJson(Map<String, dynamic> j) {
    return StoredCoupon(
      id: (j['id'] as num).toInt(),
      franchiseeId: (j['franchisee_id'] as num).toInt(),
      locationNote: j['location_note'] as String?,
      invoiceNumber: (j['invoice_number'] as String?) ?? '',
      kind: (j['kind'] as String?) ?? '',
      discountPercent: (j['discount_percent'] as num?)?.toDouble(),
      discountAmount: (j['discount_amount'] as num?)?.toDouble(),
      rewardDescription: j['reward_description'] as String?,
      publicToken: (j['public_token'] as String?) ?? '',
      status: (j['status'] as String?) ?? 'active',
      createdAtIso: (j['created_at'] as String?) ?? '',
      redeemedAtIso: j['redeemed_at'] as String?,
    );
  }

  StoredCoupon copyWith({
    String? status,
    String? redeemedAtIso,
  }) {
    return StoredCoupon(
      id: id,
      franchiseeId: franchiseeId,
      locationNote: locationNote,
      invoiceNumber: invoiceNumber,
      kind: kind,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      rewardDescription: rewardDescription,
      publicToken: publicToken,
      status: status ?? this.status,
      createdAtIso: createdAtIso,
      redeemedAtIso: redeemedAtIso ?? this.redeemedAtIso,
    );
  }

  CouponOwnerView toOwnerView(String franchiseeName) {
    return CouponOwnerView(
      id: id,
      invoiceNumber: invoiceNumber,
      kind: kind,
      publicToken: publicToken,
      qrPayload: 'fidelitity://coupon/$publicToken',
      status: status,
      franchiseeName: franchiseeName,
      locationName: locationNote,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      rewardDescription: rewardDescription,
    );
  }

  CouponClientView toClientView(String franchiseeName, String franchiseeCode) {
    return CouponClientView(
      franchiseeId: franchiseeId,
      franchiseeName: franchiseeName,
      franchiseeCode: franchiseeCode,
      locationName: locationNote,
      invoiceNumber: invoiceNumber,
      kind: kind,
      status: status,
      discountPercent: discountPercent,
      discountAmount: discountAmount,
      rewardDescription: rewardDescription,
    );
  }
}

class CouponOwnerView {
  CouponOwnerView({
    required this.id,
    required this.invoiceNumber,
    required this.kind,
    required this.publicToken,
    required this.qrPayload,
    required this.status,
    this.franchiseeName = '',
    this.locationName,
    this.discountPercent,
    this.discountAmount,
    this.rewardDescription,
  });

  final int id;
  final String invoiceNumber;
  final String kind;
  final String publicToken;
  final String qrPayload;
  final String status;
  final String franchiseeName;
  final String? locationName;
  final double? discountPercent;
  final double? discountAmount;
  final String? rewardDescription;
}

class CouponClientView {
  CouponClientView({
    required this.franchiseeId,
    required this.franchiseeName,
    required this.invoiceNumber,
    required this.kind,
    required this.status,
    this.franchiseeCode = '',
    this.locationName,
    this.discountPercent,
    this.discountAmount,
    this.rewardDescription,
  });

  final int franchiseeId;
  final String franchiseeName;
  final String franchiseeCode;
  final String? locationName;
  final String invoiceNumber;
  final String kind;
  final String status;
  final double? discountPercent;
  final double? discountAmount;
  final String? rewardDescription;
}
