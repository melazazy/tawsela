class WalletModel {
  final int vendorId;
  final double balance;
  final double pendingBalance;
  final double totalEarned;
  final DateTime? updatedAt;

  WalletModel({
    required this.vendorId,
    required this.balance,
    required this.pendingBalance,
    required this.totalEarned,
    this.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      vendorId: json['vendor_id'] as int,
      balance: (json['balance'] as num).toDouble(),
      pendingBalance: (json['pending_balance'] as num).toDouble(),
      totalEarned: (json['total_earned'] as num).toDouble(),
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }
}
