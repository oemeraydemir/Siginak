import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/review_service.dart';

/// Product IDs — bunları Google Play Console'da aynı isimle oluştur.
class PremiumProducts {
  static const String lifetimePro = 'siginak_pro_lifetime';
  static const String yearlyPro = 'siginak_pro_yearly';

  static const Set<String> all = {lifetimePro, yearlyPro};
}

enum PremiumStatus { free, trial, pro }

class PremiumProvider extends ChangeNotifier {
  static const _prefKey = 'siginak_premium_status'; // eski sürümden gelen anahtar
  static const _proTypeKey = 'siginak_pro_type'; // 'lifetime' | 'yearly'
  static const _lastVerifiedKey = 'siginak_pro_last_verified';
  static const _lastSeenKey = 'siginak_last_seen';
  static const _trialStartKey = 'siginak_trial_start';
  static const _trialUsedKey = 'siginak_trial_used';
  static const int trialDurationDays = 7;

  /// Yıllık abonelik, Google Play tarafından en son doğrulandıktan sonra bu
  /// kadar gün çevrimdışı çalışmaya devam eder (uygulama offline-first).
  /// Her açılışta Play ile yeniden doğrulanır; iptal/bitiş bu sürenin
  /// sonunda Pro'yu kapatır.
  static const int subscriptionGraceDays = 14;

  String? _proType;
  DateTime? _lastVerified;
  DateTime? _lastSeen;
  DateTime? _trialStart;
  bool _trialUsed = false;
  List<ProductDetails> _products = [];
  bool _purchasePending = false;
  String? _errorMessage;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;

  // ── Getters ──────────────────────────────────────────────────────────────

  /// Saat geriye alınarak deneme süresi uzatılamasın diye "şimdi" değeri,
  /// en son görülen zamandan önceye düşmez.
  DateTime get _now {
    final n = DateTime.now();
    return (_lastSeen != null && n.isBefore(_lastSeen!)) ? _lastSeen! : n;
  }

  bool get _proActive {
    if (_proType == 'lifetime') return true;
    if (_proType == 'yearly' && _lastVerified != null) {
      return _now.difference(_lastVerified!).inDays < subscriptionGraceDays;
    }
    return false;
  }

  PremiumStatus get status => _proActive
      ? PremiumStatus.pro
      : (isInTrial ? PremiumStatus.trial : PremiumStatus.free);

  /// Pro özelliklere erişim var mı? (gerçek Pro VEYA aktif deneme süresi)
  bool get isPro => _proActive || isInTrial;

  bool get isInTrial =>
      _trialStart != null &&
      _now.difference(_trialStart!).inDays < trialDurationDays;

  bool get hasUsedTrial => _trialUsed;

  int get trialDaysRemaining {
    if (_trialStart == null) return 0;
    final elapsed = _now.difference(_trialStart!).inHours;
    final remainingHours = (trialDurationDays * 24) - elapsed;
    if (remainingHours <= 0) return 0;
    return (remainingHours / 24).ceil();
  }

  bool get canStartTrial => !_trialUsed && !_proActive;

  List<ProductDetails> get products => _products;
  bool get purchasePending => _purchasePending;
  String? get errorMessage => _errorMessage;

  ProductDetails? get lifetimeProduct {
    try {
      return _products
          .firstWhere((p) => p.id == PremiumProducts.lifetimePro);
    } catch (_) {
      return null;
    }
  }

  ProductDetails? get yearlyProduct {
    try {
      return _products
          .firstWhere((p) => p.id == PremiumProducts.yearlyPro);
    } catch (_) {
      return null;
    }
  }

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<void> init() async {
    await _loadLocalStatus();
    final available = await InAppPurchase.instance.isAvailable();
    if (!available) return;

    _purchaseSub = InAppPurchase.instance.purchaseStream
        .listen(_onPurchaseUpdates, onError: _onPurchaseError);

    await _loadProducts();
    await _restorePurchases();
  }

  Future<void> _loadLocalStatus() async {
    final prefs = await SharedPreferences.getInstance();

    final lastSeenMs = prefs.getInt(_lastSeenKey);
    if (lastSeenMs != null) {
      _lastSeen = DateTime.fromMillisecondsSinceEpoch(lastSeenMs);
    }
    final now = _now;
    _lastSeen = now;
    await prefs.setInt(_lastSeenKey, now.millisecondsSinceEpoch);

    _proType = prefs.getString(_proTypeKey);
    final verifiedMs = prefs.getInt(_lastVerifiedKey);
    if (verifiedMs != null) {
      _lastVerified = DateTime.fromMillisecondsSinceEpoch(verifiedMs);
    }

    // Eski sürümden geçiş: tür bilinmiyorsa abonelik gibi ele al. Play
    // doğrulaması (restore) gelirse kalıcı/abonelik türü düzelir; gelmezse
    // süre dolunca Pro kapanır.
    if (_proType == null && prefs.getString(_prefKey) == PremiumStatus.pro.name) {
      _proType = 'yearly';
      _lastVerified = now;
      await prefs.setString(_proTypeKey, _proType!);
      await prefs.setInt(_lastVerifiedKey, now.millisecondsSinceEpoch);
    }

    _trialUsed = prefs.getBool(_trialUsedKey) ?? false;
    final trialStartMs = prefs.getInt(_trialStartKey);
    if (trialStartMs != null) {
      _trialStart = DateTime.fromMillisecondsSinceEpoch(trialStartMs);
    }
    notifyListeners();
  }

  Future<void> _saveEntitlement(String type) async {
    final prefs = await SharedPreferences.getInstance();
    _proType = type;
    _lastVerified = _now;
    await prefs.setString(_proTypeKey, type);
    await prefs.setInt(_lastVerifiedKey, _lastVerified!.millisecondsSinceEpoch);
  }

  // ── Trial ────────────────────────────────────────────────────────────────

  /// 7 günlük ücretsiz Pro deneme süresini başlatır.
  /// Sadece bir kez kullanılabilir (cihaz başına).
  Future<bool> startFreeTrial() async {
    if (!canStartTrial) return false;
    final prefs = await SharedPreferences.getInstance();
    final now = _now;
    _trialStart = now;
    _trialUsed = true;
    await prefs.setInt(_trialStartKey, now.millisecondsSinceEpoch);
    await prefs.setBool(_trialUsedKey, true);
    notifyListeners();
    return true;
  }

  // ── Products ─────────────────────────────────────────────────────────────

  Future<void> _loadProducts() async {
    try {
      final response = await InAppPurchase.instance
          .queryProductDetails(PremiumProducts.all);
      if (response.notFoundIDs.isNotEmpty && kDebugMode) {
        debugPrint('IAP: products not found: ${response.notFoundIDs}');
      }
      _products = response.productDetails;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Ürünler yüklenemedi: $e';
      notifyListeners();
    }
  }

  Future<void> _restorePurchases() async {
    try {
      await InAppPurchase.instance.restorePurchases();
    } catch (_) {}
  }

  void _onPurchaseUpdates(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _purchasePending = true;
          notifyListeners();
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          _verifyAndComplete(purchase);
          break;

        case PurchaseStatus.error:
          _purchasePending = false;
          _errorMessage = purchase.error?.message ?? 'Satın alma başarısız';
          notifyListeners();
          if (purchase.pendingCompletePurchase) {
            InAppPurchase.instance.completePurchase(purchase);
          }
          break;

        case PurchaseStatus.canceled:
          _purchasePending = false;
          notifyListeners();
          if (purchase.pendingCompletePurchase) {
            InAppPurchase.instance.completePurchase(purchase);
          }
          break;
      }
    }
  }

  Future<void> _verifyAndComplete(PurchaseDetails purchase) async {
    // Gerçek uygulamada burada sunucu taraflı doğrulama yapılmalı.
    final validIds = PremiumProducts.all;
    if (validIds.contains(purchase.productID)) {
      final isNewPurchase = purchase.status == PurchaseStatus.purchased;
      await _saveEntitlement(
          purchase.productID == PremiumProducts.lifetimePro
              ? 'lifetime'
              : 'yearly');
      _purchasePending = false;
      _errorMessage = null;
      notifyListeners();
      // Yalnızca gerçekten yeni bir satın almada değerlendirme iste
      // (her açılıştaki "restore" olayında rahatsız etme).
      if (isNewPurchase) {
        await ReviewService.recordPositiveAction();
        await ReviewService.recordPositiveAction();
        await ReviewService.recordPositiveAction();
        unawaited(ReviewService.maybeRequestReview());
      }
    }
    if (purchase.pendingCompletePurchase) {
      await InAppPurchase.instance.completePurchase(purchase);
    }
  }

  void _onPurchaseError(dynamic error) {
    _purchasePending = false;
    _errorMessage = 'Satın alma hatası: $error';
    notifyListeners();
  }

  Future<bool> buyLifetime() => _buy(PremiumProducts.lifetimePro);
  Future<bool> buyYearly() => _buy(PremiumProducts.yearlyPro);

  Future<bool> _buy(String productId) async {
    _errorMessage = null;
    final product = _products.where((p) => p.id == productId).firstOrNull;
    if (product == null) {
      _errorMessage = 'Ürün bulunamadı. İnternet bağlantısını kontrol et.';
      notifyListeners();
      return false;
    }
    final param = PurchaseParam(productDetails: product);
    try {
      final started =
          await InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
      return started;
    } catch (e) {
      _errorMessage = 'Satın alma başlatılamadı: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> restorePurchases() async {
    _errorMessage = null;
    await _restorePurchases();
  }

  /// Debug / test: Pro'yu manuel aktive et (sadece debug modda kullan)
  Future<void> debugActivatePro() async {
    assert(kDebugMode, 'Only callable in debug mode');
    await _saveEntitlement('lifetime');
    notifyListeners();
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}
