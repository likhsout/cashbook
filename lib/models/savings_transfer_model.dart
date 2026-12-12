class SavingsTransfer {
  final int? id;
  final String type;
  final int amount;
  final DateTime date;
  final String note;

  /// Main-ledger entry this transfer moved money against, or null when the
  /// money came from (or went to) somewhere outside the main balance.
  final int? transactionId;

  const SavingsTransfer({
    this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.note = '',
    this.transactionId,
  });

  bool get isDeposit => type == 'deposit';

  bool get isLinkedToMain => transactionId != null;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'transactionId': transactionId,
    };
  }

  factory SavingsTransfer.fromMap(Map<String, Object?> map) {
    return SavingsTransfer(
      id: map['id'] as int?,
      type: map['type'] as String,
      amount: map['amount'] as int,
      date: DateTime.parse(map['date'] as String),
      note: (map['note'] as String?) ?? '',
      transactionId: (map['transactionId'] as num?)?.toInt(),
    );
  }
}
