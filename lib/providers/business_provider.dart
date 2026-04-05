import 'package:flutter/foundation.dart';
import '../models/business.dart';
import '../repositories/business_repository.dart';

class BusinessProvider extends ChangeNotifier {
  final BusinessRepository _businessRepository;

  Business? _currentBusiness;
  List<Business> _businesses = [];
  bool _loading = false;
  String? _error;

  BusinessProvider({required BusinessRepository businessRepository})
      : _businessRepository = businessRepository;

  Business? get currentBusiness => _currentBusiness;
  List<Business> get businesses => _businesses;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadBusiness(String businessId) async {
    _setLoading(true);
    try {
      _currentBusiness = await _businessRepository.getBusiness(businessId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllBusinesses() async {
    _setLoading(true);
    try {
      _businesses = await _businessRepository.getAllBusinesses();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> createBusiness(Business business) async {
    _setLoading(true);
    try {
      await _businessRepository.createBusiness(business);
      _currentBusiness = business;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateBusiness(Business business) async {
    await _businessRepository.updateBusiness(business);
    _currentBusiness = business;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
