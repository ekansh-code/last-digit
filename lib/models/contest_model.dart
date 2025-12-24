/// Contest Model
/// Represents a contest for a match
class ContestModel {
  final String id;
  final String matchId;
  final double entryFee;
  final int totalSlots; // Always 10
  final List<int> selectedDigits; // Digits already selected (0-9)
  final String status; // 'open', 'full', 'closed', 'completed'
  final String? winningDigit; // The winning digit (0-9)
  final int? winningInning; // 1 or 2
  final DateTime createdAt;

  ContestModel({
    required this.id,
    required this.matchId,
    required this.entryFee,
    this.totalSlots = 10,
    this.selectedDigits = const [],
    this.status = 'open',
    this.winningDigit,
    this.winningInning,
    required this.createdAt,
  });

  // Get available digits
  List<int> get availableDigits {
    return List.generate(10, (index) => index)
        .where((digit) => !selectedDigits.contains(digit))
        .toList();
  }

  // Check if contest is full
  bool get isFull => selectedDigits.length >= totalSlots;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'matchId': matchId,
      'entryFee': entryFee,
      'totalSlots': totalSlots,
      'selectedDigits': selectedDigits,
      'status': status,
      'winningDigit': winningDigit,
      'winningInning': winningInning,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ContestModel.fromMap(Map<String, dynamic> map) {
    return ContestModel(
      id: map['id'] ?? '',
      matchId: map['matchId'] ?? '',
      entryFee: (map['entryFee'] ?? 0.0).toDouble(),
      totalSlots: map['totalSlots'] ?? 10,
      selectedDigits: map['selectedDigits'] != null
          ? List<int>.from(map['selectedDigits'])
          : [],
      status: map['status'] ?? 'open',
      winningDigit: map['winningDigit'],
      winningInning: map['winningInning'],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  ContestModel copyWith({
    String? id,
    String? matchId,
    double? entryFee,
    int? totalSlots,
    List<int>? selectedDigits,
    String? status,
    String? winningDigit,
    int? winningInning,
    DateTime? createdAt,
  }) {
    return ContestModel(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
      entryFee: entryFee ?? this.entryFee,
      totalSlots: totalSlots ?? this.totalSlots,
      selectedDigits: selectedDigits ?? this.selectedDigits,
      status: status ?? this.status,
      winningDigit: winningDigit ?? this.winningDigit,
      winningInning: winningInning ?? this.winningInning,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

