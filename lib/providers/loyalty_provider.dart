import 'package:flutter/foundation.dart';
import '../models/loyalty_program.dart';
import '../models/reward.dart';
import '../services/loyalty_service.dart';

class LoyaltyProvider extends ChangeNotifier {
  final LoyaltyService _loyaltyService;

  LoyaltyMembership? _membership;
  LoyaltyProgram? _program;
  bool _loading = false;
  String? _error;

  LoyaltyProvider({required LoyaltyService loyaltyService})
      : _loyaltyService = loyaltyService;

  LoyaltyMembership? get membership => _membership;
  LoyaltyProgram? get program => _program;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadProgram(String programId) async {
    _setLoading(true);
    try {
      _program = await _loyaltyService.getProgram(programId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> joinProgram({
    required String userId,
    required String programId,
  }) async {
    _setLoading(true);
    try {
      _membership = await _loyaltyService.joinProgram(
        userId: userId,
        programId: programId,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> redeemReward(Reward reward) async {
    if (_membership == null || _program == null) return;
    _setLoading(true);
    try {
      await _loyaltyService.redeemReward(
        userId: _membership!.userId,
        programId: _membership!.programId,
        reward: reward,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void watchMembership(String memberId) {
    _loyaltyService.watchMembership(memberId).listen((m) {
      _membership = m;
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
