/// Contest Participant Model
/// Represents a user's participation in a contest
class ContestParticipantModel {
  final String id;
  final String contestId;
  final String matchId;
  final String userId;
  final int selectedDigit; // 0-9
  final int selectedInning; // 1 or 2
  final String result; // 'pending', 'won', 'lost'
  final int? inningScore; // The inning score used for calculation
  final int? winningDigit; // The winning digit (last digit of inning score)
  final DateTime joinedAt;

  ContestParticipantModel({
    required this.id,
    required this.contestId,
    required this.matchId,
    required this.userId,
    required this.selectedDigit,
    required     this.selectedInning,
    this.result = 'pending',
    this.inningScore,
    this.winningDigit,
    required this.joinedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contestId': contestId,
      'matchId': matchId,
      'userId': userId,
      'selectedDigit': selectedDigit,
      'selectedInning': selectedInning,
      'result': result,
      'inningScore': inningScore,
      'winningDigit': winningDigit,
      'joinedAt': joinedAt.toIso8601String(),
    };
  }

  factory ContestParticipantModel.fromMap(Map<String, dynamic> map) {
    return ContestParticipantModel(
      id: map['id'] ?? '',
      contestId: map['contestId'] ?? '',
      matchId: map['matchId'] ?? '',
      userId: map['userId'] ?? '',
      selectedDigit: map['selectedDigit'] ?? 0,
      selectedInning: map['selectedInning'] ?? 1,
      result: map['result'] ?? 'pending',
      inningScore: map['inningScore'],
      winningDigit: map['winningDigit'],
      joinedAt: map['joinedAt'] != null
          ? DateTime.parse(map['joinedAt'])
          : DateTime.now(),
    );
  }

  ContestParticipantModel copyWith({
    String? id,
    String? contestId,
    String? matchId,
    String? userId,
    int? selectedDigit,
    int? selectedInning,
    String? result,
    int? inningScore,
    int? winningDigit,
    DateTime? joinedAt,
  }) {
    return ContestParticipantModel(
      id: id ?? this.id,
      contestId: contestId ?? this.contestId,
      matchId: matchId ?? this.matchId,
      userId: userId ?? this.userId,
      selectedDigit: selectedDigit ?? this.selectedDigit,
      selectedInning: selectedInning ?? this.selectedInning,
      result: result ?? this.result,
      inningScore: inningScore ?? this.inningScore,
      winningDigit: winningDigit ?? this.winningDigit,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }
}

