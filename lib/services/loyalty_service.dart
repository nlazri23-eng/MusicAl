import '../models/loyalty_program.dart';
import '../models/reward.dart';
import '../repositories/loyalty_repository.dart';

class LoyaltyService {
  final LoyaltyRepository _loyaltyRepository;

  LoyaltyService({required LoyaltyRepository loyaltyRepository})
      : _loyaltyRepository = loyaltyRepository;

  Future<LoyaltyProgram?> getProgram(String programId) =>
      _loyaltyRepository.getProgram(programId);

  Future<void> createProgram(LoyaltyProgram program) =>
      _loyaltyRepository.createProgram(program);

  Future<LoyaltyMembership> joinProgram({
    required String userId,
    required String programId,
  }) async {
    final existing =
        await _loyaltyRepository.getMembershipByUser(userId, programId);
    if (existing != null) return existing;

    final membership = LoyaltyMembership(
      memberId: '${userId}_$programId',
      userId: userId,
      programId: programId,
    );
    await _loyaltyRepository.createMembership(membership);
    return membership;
  }

  Future<void> awardPoints({
    required String userId,
    required String programId,
    required String action,
    required int points,
  }) async {
    final membership =
        await _loyaltyRepository.getMembershipByUser(userId, programId);
    if (membership == null) return;

    membership.totalPoints += points;
    membership.history.add(PointHistoryEntry(
      action: action,
      points: points,
      timestamp: DateTime.now(),
    ));
    await _loyaltyRepository.updateMembership(membership);
  }

  Future<void> redeemReward({
    required String userId,
    required String programId,
    required Reward reward,
  }) async {
    final membership =
        await _loyaltyRepository.getMembershipByUser(userId, programId);
    if (membership == null) throw Exception('Membership not found.');
    if (membership.totalPoints < reward.pointsRequired) {
      throw Exception('Insufficient points.');
    }
    membership.totalPoints -= reward.pointsRequired;
    membership.history.add(PointHistoryEntry(
      action: 'redeemed:${reward.name}',
      points: -reward.pointsRequired,
      timestamp: DateTime.now(),
    ));
    await _loyaltyRepository.updateMembership(membership);
  }

  Stream<LoyaltyMembership?> watchMembership(String memberId) =>
      _loyaltyRepository.watchMembership(memberId);

  RewardLevel? currentLevel(LoyaltyMembership membership, LoyaltyProgram program) {
    final sorted = [...program.rewardLevels]
      ..sort((a, b) => b.minPoints.compareTo(a.minPoints));
    for (final level in sorted) {
      if (membership.totalPoints >= level.minPoints) return level;
    }
    return null;
  }
}
